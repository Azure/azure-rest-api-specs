import { describe, expect, it, vi } from "vitest";
import {
  createAzdskRunner,
  ensureReleasePlan,
  getApiReleaseType,
  getReleasePlanResultById,
  getSdkReleaseType,
} from "../src/release-plan.ts";
import type { AzsdkRunner, ReleasePlanDetails } from "../src/types.ts";

const spawnSync = vi.hoisted(() =>
  vi.fn((_exe: string, _args: string[], _options: { env: NodeJS.ProcessEnv }) => ({
    status: 0,
    stdout: "null",
    stderr: "",
  })),
);
vi.mock("node:child_process", () => ({ spawnSync }));

it("uses the CLI's test-plan filter during discovery without changing the parent environment", () => {
  const previous = process.env.AZSDKTOOLS_AGENT_TESTING;

  createAzdskRunner(true)(["release-plan", "get"]);

  expect(spawnSync.mock.lastCall?.[2].env.AZSDKTOOLS_AGENT_TESTING).toBe("true");
  expect(process.env.AZSDKTOOLS_AGENT_TESTING).toBe(previous);
});

describe("release type helpers", () => {
  it("sets Private Preview for private specs repo", () => {
    expect(getApiReleaseType(true, "azure-rest-api-specs-pr")).toBe("Private Preview");
    expect(getApiReleaseType(false, "azure-rest-api-specs-pr")).toBe("Private Preview");
  });

  it("sets Public Preview or GA for public repo", () => {
    expect(getApiReleaseType(true, "azure-rest-api-specs")).toBe("Public Preview");
    expect(getApiReleaseType(false, "azure-rest-api-specs")).toBe("GA");
  });

  it("sets SDK release type", () => {
    expect(getSdkReleaseType(true)).toBe("beta");
    expect(getSdkReleaseType(false)).toBe("stable");
  });
});

describe("ensureReleasePlan", () => {
  function createRunner(
    outputs: Record<string, { code: number; out: string; err?: string }>,
  ): AzsdkRunner {
    return (args: string[]) => {
      const key = args.join(" ");
      const found = outputs[key];
      if (!found) {
        return { exitCode: 1, stdout: "", stderr: `Unexpected command: ${key}` };
      }

      return {
        exitCode: found.code,
        stdout: found.out,
        stderr: found.err || "",
      };
    };
  }

  const baseContext = {
    prUrl: "https://github.com/Azure/azure-rest-api-specs/pull/123",
    tspProjectPath: "specification/foo/Contoso.Service",
    specCommitSha: "a".repeat(40),
    apiReleaseType: "Public Preview" as const,
    sdkReleaseType: "beta" as const,
    targetMonth: "July 2026",
    apiVersion: "2026-06-01-preview",
    testReleasePlan: false,
  };

  const typespecPath = baseContext.tspProjectPath;

  function buildPlan(id: number, details: ReleasePlanDetails = {}) {
    return {
      release_plan_link: `https://example.test/${id}`,
      release_plan_details: {
        ReleasePlanId: id,
        WorkItemId: id,
        APISpecProjectPath: baseContext.tspProjectPath,
        SpecAPIVersion: baseContext.apiVersion,
        ApiReleaseType: 2,
        SDKReleaseType: baseContext.sdkReleaseType,
        Status: "In Progress",
        SpecCommitSHA: baseContext.specCommitSha,
        ActiveSpecPullRequest: baseContext.prUrl,
        ...details,
      },
    };
  }

  function createdPlan(id: number, details?: ReleasePlanDetails) {
    return { ...buildPlan(id, details), message: "Created release plan." };
  }

  function jsonResult(result: unknown) {
    return { exitCode: 0, stdout: JSON.stringify(result), stderr: "" };
  }

  it.each(["In Progress", "Completed", undefined])(
    "reuses the plan found by PR when its status is %s",
    (Status) => {
      const existing = buildPlan(100, { Status });
      const runner = vi.fn<AzsdkRunner>(() => jsonResult(existing));

      expect(ensureReleasePlan(baseContext, runner, false)).toMatchObject({
        outcome: "existing_by_pr",
        releasePlan: { release_plan_details: { ReleasePlanId: 100 } },
      });
      expect(runner).toHaveBeenCalledOnce();
    },
  );

  it("returns existing release plan when found by path with a different linked PR", () => {
    const runner = createRunner({
      [`release-plan get --pull-request ${baseContext.prUrl} --api-release-type Public Preview --output json`]:
        { code: 0, out: "null" },
      [`release-plan get --typespec-path ${typespecPath} --api-version 2026-06-01-preview --api-release-type Public Preview --output json`]:
        {
          code: 0,
          out: JSON.stringify(
            buildPlan(101, {
              ActiveSpecPullRequest: "https://github.com/Azure/azure-rest-api-specs/pull/122",
            }),
          ),
        },
    });

    const result = ensureReleasePlan(baseContext, runner, false);
    expect(result.outcome).toBe("existing_by_path");
    expect(result.releasePlan).toEqual(
      buildPlan(101, {
        ActiveSpecPullRequest: "https://github.com/Azure/azure-rest-api-specs/pull/122",
      }),
    );
    expect(result.details).toMatchObject({ specCommitSha: baseContext.specCommitSha });
  });

  it("creates release plan when no existing plan is found", () => {
    const runner = createRunner({
      [`release-plan get --pull-request ${baseContext.prUrl} --api-release-type Public Preview --output json`]:
        { code: 0, out: "null" },
      [`release-plan get --typespec-path ${typespecPath} --api-version 2026-06-01-preview --api-release-type Public Preview --output json`]:
        {
          code: 0,
          out: "null",
        },
      [`release-plan create --typespec-path ${typespecPath} --api-release-type Public Preview --release-month July 2026 --pull-request https://github.com/Azure/azure-rest-api-specs/pull/123 --test-release false --spec-commit-sha ${baseContext.specCommitSha} --output json`]:
        {
          code: 0,
          out: JSON.stringify(createdPlan(999)),
        },
    });

    const result = ensureReleasePlan(baseContext, runner);
    expect(result.outcome).toBe("created");
    expect(result.releasePlan).toEqual(createdPlan(999));
  });

  it.each([
    { match: "path", byPr: false, byPath: true },
    { match: "PR and path", byPr: true, byPath: true },
    { match: "PR only", byPr: true, byPath: false },
  ])(
    "replaces matching Finished history found by $match without ordinary creation eligibility",
    ({ byPr, byPath }) => {
      const finished = buildPlan(100, { Status: " FiNiShEd " });
      const replacement = createdPlan(999);
      const runner = vi
        .fn<AzsdkRunner>()
        .mockReturnValueOnce(jsonResult(byPr ? finished : null))
        .mockReturnValueOnce(jsonResult(byPath ? finished : null))
        .mockReturnValueOnce({ exitCode: 0, stdout: "0.6.61\n", stderr: "" })
        .mockReturnValueOnce(jsonResult(replacement));

      expect(ensureReleasePlan(baseContext, runner, false)).toMatchObject({
        outcome: "created",
        releasePlan: replacement,
      });
      expect(runner).toHaveBeenCalledTimes(4);
      expect(runner).toHaveBeenLastCalledWith([
        "release-plan",
        "create",
        "--typespec-path",
        typespecPath,
        "--api-release-type",
        baseContext.apiReleaseType,
        "--release-month",
        baseContext.targetMonth,
        "--pull-request",
        baseContext.prUrl,
        "--test-release",
        "false",
        "--spec-commit-sha",
        baseContext.specCommitSha,
        "--output",
        "json",
      ]);

      runner.mockReturnValueOnce(jsonResult(null)).mockReturnValueOnce(jsonResult(replacement));
      expect(ensureReleasePlan(baseContext, runner, false)).toMatchObject({
        outcome: "existing_by_path",
        releasePlan: replacement,
      });
      expect(runner).toHaveBeenCalledTimes(6);
    },
  );

  it("continues to path discovery after a finished PR plan and reuses the unfinished match", () => {
    const unfinished = buildPlan(900);
    const runner = vi
      .fn<AzsdkRunner>()
      .mockReturnValueOnce(jsonResult(buildPlan(100, { Status: "Finished" })))
      .mockReturnValueOnce(jsonResult(unfinished));

    expect(ensureReleasePlan(baseContext, runner, false)).toMatchObject({
      outcome: "existing_by_path",
      releasePlan: unfinished,
    });
    expect(runner).toHaveBeenCalledTimes(2);
  });

  it.each([
    { SpecAPIVersion: "2025-01-01-preview" },
    { APISpecProjectPath: "specification/other/Other" },
  ])("does not let an unrelated finished PR plan authorize creation (%j)", (unrelatedScope) => {
    const runner = vi
      .fn<AzsdkRunner>()
      .mockReturnValueOnce(jsonResult(buildPlan(100, { Status: "Finished", ...unrelatedScope })))
      .mockReturnValueOnce(jsonResult(null));

    expect(ensureReleasePlan(baseContext, runner, false)).toMatchObject({
      outcome: "not_found",
      releasePlan: null,
    });
    expect(runner).toHaveBeenCalledTimes(2);
  });

  it.each(["all", "multiple-versions"])(
    "does not bypass the ordinary creation gate for the version selector %s",
    (apiVersion) => {
      const finished = buildPlan(100, { Status: "Finished", SpecAPIVersion: apiVersion });
      const runner = vi
        .fn<AzsdkRunner>()
        .mockReturnValueOnce(jsonResult(null))
        .mockReturnValueOnce(jsonResult(finished));

      expect(ensureReleasePlan({ ...baseContext, apiVersion }, runner, false).outcome).toBe(
        "not_found",
      );
      expect(runner).toHaveBeenCalledTimes(2);
    },
  );

  it("does not call create for a replacement on an older CLI", () => {
    const runner = vi
      .fn<AzsdkRunner>()
      .mockReturnValueOnce(jsonResult(null))
      .mockReturnValueOnce(jsonResult(buildPlan(100, { Status: "Finished" })))
      .mockReturnValueOnce({ exitCode: 0, stdout: "0.6.59\n", stderr: "" });

    expect(() => ensureReleasePlan(baseContext, runner, false)).toThrow(
      "requires azsdk CLI 0.6.61 or later; found 0.6.59",
    );
    expect(runner).toHaveBeenCalledTimes(3);
    expect(runner).toHaveBeenLastCalledWith(["--version"]);
  });

  it("requires a resolved PR before attempting to replace a finished plan", () => {
    const runner = vi.fn<AzsdkRunner>(() => jsonResult(buildPlan(100, { Status: "Finished" })));

    expect(() => ensureReleasePlan({ ...baseContext, prUrl: undefined }, runner, false)).toThrow(
      "No pull request URL could be resolved",
    );
    expect(runner).toHaveBeenCalledOnce();
  });

  it.each([
    [
      "An existing release plan (ID: 90) was found for TypeSpec project 'example' with API version '2026-06-01-preview'. No new release plan was created.",
      "existing_by_path",
    ],
    [
      `An active release plan already exists for the TypeSpec project: ${typespecPath}. Release plan link: https://example.test/90`,
      "existing_by_path",
    ],
    [
      `A Public Preview release plan already exists for the pull request: ${baseContext.prUrl}. Release plan link: https://example.test/90`,
      "existing_by_pr",
    ],
  ])("reports CLI duplicate detection as reuse (%s)", (message, outcome) => {
    const reused = { ...buildPlan(90), message };
    const runner = vi
      .fn<AzsdkRunner>()
      .mockReturnValueOnce(jsonResult(null))
      .mockReturnValueOnce(jsonResult(buildPlan(100, { Status: "Finished" })))
      .mockReturnValueOnce({ exitCode: 0, stdout: "0.6.61", stderr: "" })
      .mockReturnValueOnce(jsonResult(reused));

    expect(ensureReleasePlan(baseContext, runner, false)).toMatchObject({
      outcome,
      releasePlan: reused,
    });
  });

  it("does not return a finished plan reused by create as a successful replacement", () => {
    const finished = buildPlan(100, { Status: "Finished" });
    const runner = vi
      .fn<AzsdkRunner>()
      .mockReturnValueOnce(jsonResult(null))
      .mockReturnValueOnce(jsonResult(finished))
      .mockReturnValueOnce({ exitCode: 0, stdout: "0.6.61", stderr: "" })
      .mockReturnValueOnce(
        jsonResult({ ...finished, message: "An existing release plan (ID: 100) was found." }),
      );

    expect(() => ensureReleasePlan(baseContext, runner, false)).toThrow(
      "returned an existing Finished plan instead of a replacement",
    );
  });

  it("does not report creation when the CLI response does not distinguish it from reuse", () => {
    const runner = vi
      .fn<AzsdkRunner>()
      .mockReturnValueOnce(jsonResult(null))
      .mockReturnValueOnce(jsonResult(null))
      .mockReturnValueOnce(jsonResult(buildPlan(100)));

    expect(() => ensureReleasePlan(baseContext, runner)).toThrow(
      "Unexpected release plan create response message",
    );
  });

  it("passes test-release true when enabled", () => {
    const testReleaseContext = { ...baseContext, testReleasePlan: true };
    const runner = createRunner({
      [`release-plan get --pull-request ${baseContext.prUrl} --api-release-type Public Preview --output json`]:
        { code: 0, out: "null" },
      [`release-plan get --typespec-path ${typespecPath} --api-version 2026-06-01-preview --api-release-type Public Preview --output json`]:
        {
          code: 0,
          out: "null",
        },
      [`release-plan create --typespec-path ${typespecPath} --api-release-type Public Preview --release-month July 2026 --pull-request https://github.com/Azure/azure-rest-api-specs/pull/123 --test-release true --spec-commit-sha ${baseContext.specCommitSha} --output json`]:
        {
          code: 0,
          out: JSON.stringify(createdPlan(1000)),
        },
    });

    const result = ensureReleasePlan(testReleaseContext, runner);
    expect(result.outcome).toBe("created");
    expect(result.releasePlan).toEqual(createdPlan(1000));
  });

  describe("getReleasePlanResultById", () => {
    it("gets only the requested release plan even when it is finished", () => {
      const finished = buildPlan(12345, { Status: "Finished" });
      const runner = vi.fn<AzsdkRunner>(() => jsonResult(finished));

      const result = getReleasePlanResultById(" 12345 ", runner);

      expect(runner).toHaveBeenCalledOnce();
      expect(runner).toHaveBeenCalledWith([
        "release-plan",
        "get",
        "--release-plan-id",
        "12345",
        "--output",
        "json",
      ]);
      expect(result).toEqual({
        outcome: "existing_by_id",
        releasePlan: finished,
        details: { releasePlanId: "12345" },
      });
    });
  });

  it("handles azsdk command failure on get", () => {
    const runner = vi.fn().mockReturnValue({
      exitCode: 1,
      stdout: "",
      stderr: "azsdk command not found",
    });

    expect(() => ensureReleasePlan(baseContext, runner)).toThrow("azsdk command not found");
  });

  it("handles malformed JSON response from get", () => {
    const runner = vi.fn().mockReturnValue({
      exitCode: 0,
      stdout: "{ invalid json",
      stderr: "",
    });

    expect(() => ensureReleasePlan(baseContext, runner)).toThrow("Failed to parse JSON");
  });

  it("handles malformed JSON response from create", () => {
    const runner = createRunner({
      [`release-plan get --pull-request ${baseContext.prUrl} --api-release-type Public Preview --output json`]:
        { code: 0, out: "null" },
      [`release-plan get --typespec-path ${typespecPath} --api-version 2026-06-01-preview --api-release-type Public Preview --output json`]:
        {
          code: 0,
          out: "null",
        },
      [`release-plan create --typespec-path ${typespecPath} --api-release-type Public Preview --release-month July 2026 --pull-request https://github.com/Azure/azure-rest-api-specs/pull/123 --test-release false --spec-commit-sha ${baseContext.specCommitSha} --output json`]:
        {
          code: 0,
          out: "{ broken json",
        },
    });

    expect(() => ensureReleasePlan(baseContext, runner)).toThrow("Failed to parse JSON");
  });

  it("handles create command failure", () => {
    const runner = createRunner({
      [`release-plan get --pull-request ${baseContext.prUrl} --api-release-type Public Preview --output json`]:
        { code: 0, out: "null" },
      [`release-plan get --typespec-path ${typespecPath} --api-version 2026-06-01-preview --api-release-type Public Preview --output json`]:
        {
          code: 0,
          out: "null",
        },
      [`release-plan create --typespec-path ${typespecPath} --api-release-type Public Preview --release-month July 2026 --pull-request https://github.com/Azure/azure-rest-api-specs/pull/123 --test-release false --spec-commit-sha ${baseContext.specCommitSha} --output json`]:
        {
          code: 1,
          out: "",
          err: "Cannot create release plan",
        },
    });

    expect(() => ensureReleasePlan(baseContext, runner)).toThrow("Cannot create release plan");
  });

  it("correctly handles december to january month wrap", () => {
    const decContext = { ...baseContext, targetMonth: "December 2025" };
    const runner = createRunner({
      [`release-plan get --pull-request ${baseContext.prUrl} --api-release-type Public Preview --output json`]:
        { code: 0, out: "null" },
      [`release-plan get --typespec-path ${typespecPath} --api-version 2026-06-01-preview --api-release-type Public Preview --output json`]:
        {
          code: 0,
          out: "null",
        },
      [`release-plan create --typespec-path ${typespecPath} --api-release-type Public Preview --release-month December 2025 --pull-request https://github.com/Azure/azure-rest-api-specs/pull/123 --test-release false --spec-commit-sha ${baseContext.specCommitSha} --output json`]:
        {
          code: 0,
          out: JSON.stringify(createdPlan(500)),
        },
    });

    const result = ensureReleasePlan(decContext, runner);
    expect(result.outcome).toBe("created");
  });

  it("uses relative tsp path for create command", () => {
    let capturedArgs: string[] = [];
    const runner = (args: string[]) => {
      if (args.includes("create")) {
        capturedArgs = args;
      }
      if (args.includes("get") && !args.includes("--workitem-id")) {
        return { exitCode: 0, stdout: "null", stderr: "" };
      }
      return jsonResult(createdPlan(42));
    };

    ensureReleasePlan(baseContext, runner);
    const typespecPathArg = capturedArgs.indexOf("--typespec-path");
    expect(capturedArgs[typespecPathArg + 1]).toBe(typespecPath);
  });

  it("returns not_found when ordinary creation is not allowed and no plan exists", () => {
    const runner = vi.fn<AzsdkRunner>(() => ({ exitCode: 0, stdout: "null", stderr: "" }));
    const result = ensureReleasePlan(baseContext, runner, false);

    expect(result.outcome).toBe("not_found");
    expect(result.releasePlan).toBeNull();
    expect(runner).toHaveBeenCalledTimes(2);
  });

  it.each(["Public Preview", "GA", "Private Preview"] as const)(
    "filters PR lookup by %s and does not update during discovery",
    (apiReleaseType) => {
      const runner = vi.fn<AzsdkRunner>(() => ({
        exitCode: 0,
        stdout: JSON.stringify(buildPlan(100)),
        stderr: "",
      }));

      expect(ensureReleasePlan({ ...baseContext, apiReleaseType }, runner).outcome).toBe(
        "existing_by_pr",
      );
      expect(runner).toHaveBeenCalledOnce();
      expect(runner).toHaveBeenCalledWith([
        "release-plan",
        "get",
        "--pull-request",
        baseContext.prUrl,
        "--api-release-type",
        apiReleaseType,
        "--output",
        "json",
      ]);
    },
  );

  it("creates private-preview tracking plans without a public commit pin", () => {
    const runner = vi.fn<AzsdkRunner>((args) =>
      jsonResult(args[1] === "get" ? null : createdPlan(999, { Status: "Finished" })),
    );
    expect(
      ensureReleasePlan(
        { ...baseContext, apiReleaseType: "Private Preview", apiVersion: "" },
        runner,
      ).outcome,
    ).toBe("created");
    expect(runner.mock.calls.at(-1)![0]).not.toContain("--spec-commit-sha");
  });

  it("returns existing plans with an empty API version", () => {
    const plan = buildPlan(100, { SpecAPIVersion: "" });
    const runner = vi.fn<AzsdkRunner>((args) => ({
      exitCode: 0,
      stdout: JSON.stringify(args.includes("--pull-request") ? null : plan),
      stderr: "",
    }));
    expect(ensureReleasePlan({ ...baseContext, apiVersion: "" }, runner).releasePlan).toEqual(plan);
    expect(runner).toHaveBeenLastCalledWith(expect.arrayContaining(["--api-version", ""]));
  });
});
