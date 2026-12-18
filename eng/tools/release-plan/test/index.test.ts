import { existsSync, mkdtempSync, readFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import type {
  CommitProjectInfoResult,
  EnsureReleasePlanResult,
  OctokitLike,
} from "../src/types.ts";

const mocks = vi.hoisted(() => ({
  parseCliArguments: vi.fn(),
  getTypeSpecProjectInfoFromCommit: vi.fn(),
  createComment: vi.fn<NonNullable<OctokitLike["rest"]["issues"]>["createComment"]>(),
  ensureReleasePlan: vi.fn(),
  runner: vi.fn(),
}));

vi.mock("../src/args.ts", () => ({ parseCliArguments: mocks.parseCliArguments }));
vi.mock("../src/typespec-project.ts", async (importOriginal) => ({
  ...(await importOriginal<typeof import("../src/typespec-project.ts")>()),
  createOctokit: () => ({ rest: { issues: { createComment: mocks.createComment } } }),
  getTypeSpecProjectInfoFromCommit: mocks.getTypeSpecProjectInfoFromCommit,
}));
vi.mock("../src/release-plan.ts", async (importOriginal) => ({
  ...(await importOriginal<typeof import("../src/release-plan.ts")>()),
  createAzdskRunner: () => mocks.runner,
  ensureReleasePlan: mocks.ensureReleasePlan,
}));

import { main } from "../src/index.ts";

let workspace: string;
let outputFile: string;
const projectPath = "specification/security/resource-manager/Microsoft.Security/Security";

beforeEach(() => {
  vi.clearAllMocks();
  workspace = mkdtempSync(join(tmpdir(), "release-plan-main-"));
  outputFile = join(workspace, "release-plan.json");
  mocks.parseCliArguments.mockReturnValue({
    commitSha: "abc123",
    owner: "Azure",
    repo: "azure-rest-api-specs",
    workspace,
    outputFile,
    testReleasePlan: false,
  });
  mocks.createComment.mockResolvedValue(undefined);
});

afterEach(() => {
  rmSync(workspace, { recursive: true, force: true });
});

describe("release plan CLI", () => {
  it("does not allow creation for an unrelated filename ending with tspconfig.yaml", async () => {
    const discovery: CommitProjectInfoResult = {
      projectInfo: {
        tspProjectPath: projectPath,
        apiVersion: "2026-01-01-preview",
        isPreview: true,
      },
      changedFiles: [
        { filename: `${projectPath}/main.tsp`, status: "modified" },
        { filename: "specification/other/custom-tspconfig.yaml", status: "modified" },
      ],
      prNumber: 42,
      hasNewApiVersionLabel: false,
    };
    mocks.getTypeSpecProjectInfoFromCommit.mockResolvedValue(discovery);
    mocks.ensureReleasePlan.mockReturnValue({
      outcome: "not_found",
      releasePlan: null,
      details: {},
    });

    await main();

    expect(mocks.ensureReleasePlan).toHaveBeenCalledExactlyOnceWith(
      expect.objectContaining({ tspProjectPath: projectPath }),
      mocks.runner,
      false,
    );
    expect(mocks.createComment).not.toHaveBeenCalled();
  });

  it.each([
    { outcome: "created", message: "Created release plan." },
    {
      outcome: "existing_by_path",
      message:
        "An existing release plan (ID: 123) was found for TypeSpec project with the same API version. No new release plan was created.",
    },
  ])(
    "publishes the $outcome plan for an unlabeled same-version patch",
    async ({ outcome, message }) => {
      const { ensureReleasePlan } =
        await vi.importActual<typeof import("../src/release-plan.ts")>("../src/release-plan.ts");
      const discovery: CommitProjectInfoResult = {
        projectInfo: {
          tspProjectPath: projectPath,
          apiVersion: "2026-01-01-preview",
          isPreview: true,
        },
        changedFiles: [{ filename: `${projectPath}/main.tsp`, status: "modified" }],
        prNumber: 42,
        hasNewApiVersionLabel: false,
      };
      const plan = {
        release_plan_link: "https://example.test/plan/123",
        release_plan_details: {
          ReleasePlanId: 123,
          WorkItemId: 234,
          APISpecProjectPath: projectPath,
          Status: "In Progress",
        },
      };
      mocks.getTypeSpecProjectInfoFromCommit.mockResolvedValue(discovery);
      mocks.ensureReleasePlan.mockImplementationOnce(ensureReleasePlan);
      mocks.runner
        .mockReturnValueOnce({
          exitCode: 1,
          stdout: "",
          stderr: "Failed to get release plan details.",
        })
        .mockReturnValueOnce({
          exitCode: 0,
          stdout: JSON.stringify({
            release_plan_details: {
              ...plan.release_plan_details,
              ReleasePlanId: 99,
              Status: "Finished",
            },
          }),
          stderr: "",
        })
        .mockReturnValueOnce({ exitCode: 0, stdout: "0.6.61", stderr: "" })
        .mockReturnValueOnce({
          exitCode: 0,
          stdout: JSON.stringify({ ...plan, message }),
          stderr: "",
        });

      await main();

      expect(mocks.runner).toHaveBeenLastCalledWith(
        expect.arrayContaining(["release-plan", "create", "--spec-commit-sha", "abc123"]),
      );
      expect(JSON.parse(readFileSync(outputFile, "utf8"))).toMatchObject({
        outcome,
        releasePlan: plan,
        details: { apiVersion: discovery.projectInfo?.apiVersion, specCommitSha: "abc123" },
      });
      if (outcome === "created") {
        expect(mocks.createComment).toHaveBeenCalledOnce();
        const [comment] = mocks.createComment.mock.calls[0];
        expect(comment.issue_number).toBe(42);
        expect(comment.body).toContain("| **Release Plan ID** | 123 |");
        expect(comment.body).toContain(plan.release_plan_link);
      } else {
        expect(mocks.createComment).not.toHaveBeenCalled();
      }
    },
  );

  it("retrieves a Finished plan directly by ID without discovering or creating one", async () => {
    const plan = { release_plan_details: { ReleasePlanId: 99, Status: "Finished" } };
    mocks.parseCliArguments.mockReturnValue({
      commitSha: "abc123",
      releasePlanId: "99",
      outputFile,
    });
    mocks.runner.mockReturnValueOnce({ exitCode: 0, stdout: JSON.stringify(plan), stderr: "" });

    await main();

    expect(mocks.getTypeSpecProjectInfoFromCommit).not.toHaveBeenCalled();
    expect(mocks.ensureReleasePlan).not.toHaveBeenCalled();
    expect(mocks.runner).toHaveBeenCalledExactlyOnceWith([
      "release-plan",
      "get",
      "--release-plan-id",
      "99",
      "--output",
      "json",
    ]);
    expect(JSON.parse(readFileSync(outputFile, "utf8"))).toEqual({
      outcome: "existing_by_id",
      releasePlan: plan,
      details: { releasePlanId: "99" },
    });
    expect(mocks.createComment).not.toHaveBeenCalled();
  });

  it("only comments when multiple projects remain, without creating a plan or SDK artifact", async () => {
    const paths = [projectPath, "specification/other/Other"];
    const result: CommitProjectInfoResult = {
      projectInfo: null,
      changedFiles: [{ filename: `${projectPath}/tspconfig.yaml`, status: "modified" }],
      multipleProjectPaths: paths,
      prNumber: 42,
      hasNewApiVersionLabel: true,
    };
    mocks.getTypeSpecProjectInfoFromCommit.mockResolvedValue(result);

    await main();

    expect(mocks.ensureReleasePlan).not.toHaveBeenCalled();
    expect(mocks.runner).not.toHaveBeenCalled();
    expect(existsSync(outputFile)).toBe(false);
    expect(mocks.createComment).toHaveBeenCalledOnce();
    const [comment] = mocks.createComment.mock.calls[0];
    expect(comment).toMatchObject({
      owner: "Azure",
      repo: "azure-rest-api-specs",
      issue_number: 42,
    });
    const body = comment.body;
    expect(body).toContain("Release Plan Creation Skipped");
    for (const path of paths) {
      expect(body).toContain(path);
    }
  });

  it("skips ambiguous commits without trying to comment when no PR is associated", async () => {
    const result: CommitProjectInfoResult = {
      projectInfo: null,
      changedFiles: [],
      multipleProjectPaths: [projectPath, "specification/other/Other"],
      hasNewApiVersionLabel: false,
    };
    mocks.getTypeSpecProjectInfoFromCommit.mockResolvedValue(result);

    await main();

    expect(mocks.createComment).not.toHaveBeenCalled();
    expect(mocks.ensureReleasePlan).not.toHaveBeenCalled();
    expect(existsSync(outputFile)).toBe(false);
  });

  it.each([true, false])(
    "reports a missing API version without creating a plan (associated PR: %s)",
    async (hasPr) => {
      const message =
        "No API version found in TypeSpec metadata. Configure api-version in tspconfig.yaml emitter options.";
      const discovery: CommitProjectInfoResult = {
        projectInfo: null,
        changedFiles: [{ filename: `${projectPath}/tspconfig.yaml`, status: "modified" }],
        projectError: { tspProjectPath: projectPath, message },
        prNumber: hasPr ? 42 : undefined,
        hasNewApiVersionLabel: false,
      };
      mocks.getTypeSpecProjectInfoFromCommit.mockResolvedValue(discovery);

      await main();

      expect(mocks.ensureReleasePlan).not.toHaveBeenCalled();
      expect(mocks.runner).not.toHaveBeenCalled();
      expect(existsSync(outputFile)).toBe(false);
      expect(mocks.createComment).toHaveBeenCalledTimes(hasPr ? 1 : 0);
      if (hasPr) {
        const [comment] = mocks.createComment.mock.calls[0];
        expect(comment.issue_number).toBe(42);
        expect(comment.body).toContain("Release Plan Creation Failed");
        expect(comment.body).toContain(message);
        expect(comment.body).toContain(projectPath);
      }
    },
  );

  it.each(["all", "multiple-versions"])(
    "allows private-preview plan processing for version %s",
    async (apiVersion) => {
      mocks.parseCliArguments.mockReturnValue({
        commitSha: "abc123",
        owner: "Azure",
        repo: "azure-rest-api-specs-pr",
        workspace,
        outputFile,
        testReleasePlan: false,
      });
      const discovery: CommitProjectInfoResult = {
        projectInfo: { tspProjectPath: projectPath, apiVersion, isPreview: false },
        changedFiles: [{ filename: `${projectPath}/tspconfig.yaml`, status: "modified" }],
        prNumber: 42,
        hasNewApiVersionLabel: false,
      };
      const plan: EnsureReleasePlanResult = {
        outcome: "created",
        releasePlan: { ReleasePlanId: 123 },
        details: { releasePlanId: "123" },
      };
      mocks.getTypeSpecProjectInfoFromCommit.mockResolvedValue(discovery);
      mocks.ensureReleasePlan.mockReturnValue(plan);

      await main();

      expect(mocks.ensureReleasePlan).toHaveBeenCalledExactlyOnceWith(
        expect.objectContaining({ apiVersion, apiReleaseType: "Private Preview" }),
        mocks.runner,
        true,
      );
      expect(existsSync(outputFile)).toBe(true);
      expect(mocks.createComment).toHaveBeenCalledOnce();
      expect(mocks.createComment.mock.calls[0][0].body).toContain(`\`${apiVersion}\``);
    },
  );

  it("includes the resolved project path in a successful creation comment", async () => {
    const discovery: CommitProjectInfoResult = {
      projectInfo: {
        tspProjectPath: projectPath,
        apiVersion: "2026-01-01-preview",
        isPreview: true,
      },
      changedFiles: [{ filename: `${projectPath}/tspconfig.yaml`, status: "modified" }],
      prNumber: 42,
      hasNewApiVersionLabel: false,
    };
    const plan: EnsureReleasePlanResult = {
      outcome: "created",
      releasePlan: { ReleasePlanId: 123, release_plan_link: "https://example.com/plan/123" },
      details: { releasePlanId: "123" },
    };
    mocks.getTypeSpecProjectInfoFromCommit.mockResolvedValue(discovery);
    mocks.ensureReleasePlan.mockReturnValue(plan);

    await main();

    expect(mocks.ensureReleasePlan).toHaveBeenCalledExactlyOnceWith(
      expect.objectContaining({ tspProjectPath: projectPath }),
      mocks.runner,
      true,
    );
    expect(mocks.createComment).toHaveBeenCalledOnce();
    const [comment] = mocks.createComment.mock.calls[0];
    expect(comment).toMatchObject({
      owner: "Azure",
      repo: "azure-rest-api-specs",
      issue_number: 42,
    });
    expect(comment.body).toContain(`| **TypeSpec Project** | \`${projectPath}\` |`);
    expect(existsSync(outputFile)).toBe(true);
  });
});
