import { spawnSync } from "node:child_process";
import path, { join } from "node:path";
import process from "node:process";
import type {
  ApiReleaseType,
  AzsdkRunner,
  CommandResult,
  EnsureReleasePlanResult,
  ReleasePlanCommandContext,
  ReleasePlanData,
} from "./types.ts";

/**
 * Create a runner that invokes azsdk using the AZSDK environment variable when present.
 * @param testReleasePlan Whether discovery should search test plans
 * @returns Runner function that executes azsdk commands
 */
export function createAzdskRunner(testReleasePlan = false): AzsdkRunner {
  // `release-plan get` reads test mode from the environment, not `--test-release`.
  return (args: string[]) => runAzdskCommand(args, testReleasePlan);
}

/**
 * Reuses an unfinished plan by PR or path, or creates a plan when eligible.
 * @param context The release plan command context containing PR, project, and release info
 * @param runner Function to execute azsdk release-plan commands
 * @param allowCreate Whether creation is allowed without matching finished history
 * @returns Result indicating whether a plan was reused, created, or not found
 */
export function ensureReleasePlan(
  context: ReleasePlanCommandContext,
  runner: AzsdkRunner,
  allowCreate = true,
): EnsureReleasePlanResult {
  const existingByPr = context.prUrl
    ? runGetReleasePlanByPr(context.prUrl, context.apiReleaseType, runner)
    : null;
  if (existingByPr && !isFinished(existingByPr)) {
    return {
      outcome: "existing_by_pr",
      releasePlan: existingByPr,
      details: buildDetails(context),
    };
  }

  const existingByPath = runGetReleasePlanByPath(
    context.tspProjectPath,
    context.apiVersion,
    context.apiReleaseType,
    runner,
  );
  if (existingByPath && !isFinished(existingByPath)) {
    return {
      outcome: "existing_by_path",
      releasePlan: existingByPath,
      details: buildDetails(context),
    };
  }

  // Both lookups filter by release type, but PR lookup does not filter by project or version.
  const prPlan = existingByPr?.release_plan_details;
  const apiVersion = context.apiVersion.trim().toLowerCase();
  const hasMatchingFinishedHistory =
    !["", "all", "multiple-versions"].includes(apiVersion) &&
    (existingByPath !== null ||
      (prPlan?.APISpecProjectPath?.replaceAll("\\", "/") === context.tspProjectPath &&
        prPlan.SpecAPIVersion?.trim().toLowerCase() === apiVersion));
  if (!allowCreate && !hasMatchingFinishedHistory) {
    return {
      outcome: "not_found",
      releasePlan: null,
      details: buildDetails(context),
    };
  }

  return {
    ...runCreateReleasePlan(context, runner, existingByPr !== null || existingByPath !== null),
    details: buildDetails(context),
  };
}

function isFinished(plan: ReleasePlanData): boolean {
  return plan.release_plan_details?.Status?.trim().toLowerCase() === "finished";
}

/**
 * Builds details object for release plan result.
 * @param context The release plan command context
 * @returns Details object with PR, project, version, and release info
 */
function buildDetails(context: ReleasePlanCommandContext): EnsureReleasePlanResult["details"] {
  return {
    prUrl: context.prUrl ?? "",
    tspProjectPath: context.tspProjectPath,
    apiVersion: context.apiVersion,
    specCommitSha: context.specCommitSha,
    apiReleaseType: context.apiReleaseType,
    sdkReleaseType: context.sdkReleaseType,
    targetReleaseMonth: context.targetMonth,
  };
}

/**
 * Retrieves release plan by pull request URL and API release type.
 * @param prUrl GitHub PR URL (e.g., https://github.com/owner/repo/pull/123)
 * @param apiReleaseType API release type to match
 * @param runner Function to execute azsdk commands
 * @returns Release plan object if found, null if not found or error occurred
 */
function runGetReleasePlanByPr(
  prUrl: string,
  apiReleaseType: ApiReleaseType,
  runner: AzsdkRunner,
): ReleasePlanData | null {
  const args = [
    "release-plan",
    "get",
    "--pull-request",
    prUrl,
    "--api-release-type",
    apiReleaseType,
    "--output",
    "json",
  ];
  return parseReleasePlanResult(runner(args));
}

/**
 * Retrieves release plan by TypeSpec project path, API version, and API release type.
 * @param tspProjectPath Path to TypeSpec project (relative to workspace)
 * @param apiVersion API version to match
 * @param apiReleaseType API release type (Private Preview, Public Preview, or GA)
 * @param runner Function to execute azsdk commands
 * @returns Release plan object if found, null if not found or error occurred
 */
function runGetReleasePlanByPath(
  tspProjectPath: string,
  apiVersion: string,
  apiReleaseType: ApiReleaseType,
  runner: AzsdkRunner,
): ReleasePlanData | null {
  const args = [
    "release-plan",
    "get",
    "--typespec-path",
    tspProjectPath,
    "--api-version",
    apiVersion,
    "--api-release-type",
    apiReleaseType,
    "--output",
    "json",
  ];
  return parseReleasePlanResult(runner(args));
}

/**
 * Parses release plan command result.
 * @param result Command execution result with exit code and output
 * @returns Parsed release plan object if successful, null if failed or empty
 */
function parseReleasePlanResult(result: CommandResult): ReleasePlanData | null {
  if (result.exitCode !== 0) {
    return null;
  }

  try {
    const parsed: unknown = JSON.parse(result.stdout);
    if (parsed === null) {
      return null;
    }
    if (typeof parsed !== "object" || Array.isArray(parsed)) {
      return null;
    }
    return parsed as ReleasePlanData;
  } catch {
    return null;
  }
}

/**
 * Creates a release plan or returns the unfinished plan the CLI found during its duplicate check.
 * @param context The release plan command context with all required parameters
 * @param runner Function to execute azsdk commands
 * @param foundFinishedPlan Whether discovery found a finished plan before calling create
 * @returns Release plan and whether it was created or reused
 * @throws Error if creation fails or output cannot be parsed
 */
function runCreateReleasePlan(
  context: ReleasePlanCommandContext,
  runner: AzsdkRunner,
  foundFinishedPlan: boolean,
): Pick<EnsureReleasePlanResult, "outcome" | "releasePlan"> {
  if (!context.prUrl) {
    throw new Error(
      "No pull request URL could be resolved for this commit; cannot create release plan.",
    );
  }

  if (foundFinishedPlan) {
    requireFinishedPlanReplacementSupport(runner);
  }

  const args = [
    "release-plan",
    "create",
    "--typespec-path",
    context.tspProjectPath,
    "--api-release-type",
    context.apiReleaseType,
    "--release-month",
    context.targetMonth,
    "--pull-request",
    context.prUrl,
    "--test-release",
    String(context.testReleasePlan),
    ...(context.apiReleaseType === "Private Preview"
      ? []
      : ["--spec-commit-sha", context.specCommitSha]),
    "--output",
    "json",
  ];

  const result = runner(args);
  if (result.exitCode !== 0) {
    throw new Error(`Release plan create failed. ${result.stderr || result.stdout}`);
  }

  const releasePlan = parseReleasePlanResult(result);
  if (!releasePlan) {
    throw new Error(`Failed to parse JSON from azsdk output: ${result.stdout}`);
  }
  if (!releasePlan.release_plan_details?.ReleasePlanId) {
    throw new Error("Release plan create returned no plan ID.");
  }

  // azsdk 0.6.61 returns the same JSON shape for creation and reuse. Only its explicit
  // creation message proves a new plan was created.
  const message = releasePlan.message;
  if (message === "Created release plan.") {
    return { outcome: "created", releasePlan };
  }
  if (isFinished(releasePlan)) {
    throw new Error(
      "Release plan create returned an existing Finished plan instead of a replacement.",
    );
  }
  if (typeof message === "string") {
    if (
      message.startsWith("An existing release plan (ID: ") ||
      message.startsWith("An active release plan already exists for the TypeSpec project: ")
    ) {
      return { outcome: "existing_by_path", releasePlan };
    }
    if (
      message.startsWith(
        `A ${context.apiReleaseType} release plan already exists for the pull request: `,
      )
    ) {
      return { outcome: "existing_by_pr", releasePlan };
    }
  }
  throw new Error(`Unexpected release plan create response message: ${String(message)}`);
}

function requireFinishedPlanReplacementSupport(runner: AzsdkRunner): void {
  const result = runner(["--version"]);
  const version = result.stdout.trim();
  const match = /^(\d+)\.(\d+)\.(\d+)(?:\+[\w.-]+)?$/.exec(version);
  if (result.exitCode === 0 && match) {
    const [, major, minor, patch] = match.map(Number);
    if (major > 0 || minor > 6 || (minor === 6 && patch >= 61)) {
      return;
    }
  }
  throw new Error(
    `Replacing a finished release plan requires azsdk CLI 0.6.61 or later; found ${version || result.stderr.trim() || "unknown version"}.`,
  );
}

/**
 * Run azsdk command synchronously.
 * @param args Command arguments to pass to azsdk
 * @param testReleasePlan Whether to opt into azsdk test mode
 * @returns Command execution result with exit code and output
 */
export function runAzdskCommand(args: string[], testReleasePlan = false): CommandResult {
  const envPath = process.env.PATH || "";
  const home = process.env.HOME || process.env.USERPROFILE || "";
  const homeBin = home ? join(home, "bin") : "";
  const mergedPath = homeBin ? `${homeBin}${path.delimiter}${envPath}` : envPath;
  const executable = process.env.AZSDK?.trim() || "azsdk";

  const result = spawnSync(executable, args, {
    encoding: "utf8",
    env: {
      ...process.env,
      PATH: mergedPath,
      ...(testReleasePlan ? { AZSDKTOOLS_AGENT_TESTING: "true" } : {}),
    },
  });

  return {
    exitCode: result.status ?? 1,
    stdout: result.stdout || "",
    stderr: result.stderr || "",
  };
}

/**
 * Retrieves release plan details by release plan id.
 * @param releasePlanId Release plan id
 * @param runner Optional runner used to execute the azsdk command
 * @returns Parsed release plan object
 * @throws Error if command fails or output cannot be parsed
 */
export function getReleasePlanById(releasePlanId: string, runner?: AzsdkRunner): ReleasePlanData {
  const trimmedId = releasePlanId.trim();
  if (!trimmedId) {
    throw new Error("releasePlanId is required.");
  }

  const run: AzsdkRunner = runner ?? ((args: string[]) => runAzdskCommand(args));
  const result = run(["release-plan", "get", "--release-plan-id", trimmedId, "--output", "json"]);

  if (result.exitCode !== 0) {
    throw new Error(`Release plan get failed. ${result.stderr || result.stdout}`);
  }

  try {
    const parsed: unknown = JSON.parse(result.stdout);
    if (parsed === null || typeof parsed !== "object" || Array.isArray(parsed)) {
      throw new Error(`Expected JSON object from azsdk output: ${result.stdout}`);
    }
    return parsed as ReleasePlanData;
  } catch {
    throw new Error(`Failed to parse JSON from azsdk output: ${result.stdout}`);
  }
}

/**
 * Retrieves a release plan directly by id without running discovery or creation.
 */
export function getReleasePlanResultById(
  releasePlanId: string,
  runner: AzsdkRunner,
): EnsureReleasePlanResult {
  const trimmedId = releasePlanId.trim();
  return {
    outcome: "existing_by_id",
    releasePlan: getReleasePlanById(trimmedId, runner),
    details: { releasePlanId: trimmedId },
  };
}

/**
 * Computes the target release month as "Month YYYY" for next month.
 * @returns Target release month string (e.g., "July 2026")
 */
export function getNextMonthTarget(): string {
  const now = new Date();
  const nextMonth = new Date(now.getFullYear(), now.getMonth() + 1, 1);
  const monthNames = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December",
  ];
  return `${monthNames[nextMonth.getMonth()]} ${nextMonth.getFullYear()}`;
}

/**
 * Determine API release type based on repo and preview status.
 * Private Preview for azure-rest-api-specs-pr repo, otherwise Public Preview or GA.
 * @param isPreview Whether the API version is a preview version
 * @param repoName Repository name (azure-rest-api-specs or azure-rest-api-specs-pr)
 * @returns API release type (Private Preview, Public Preview, or GA)
 */
export function getApiReleaseType(isPreview: boolean, repoName: string): ApiReleaseType {
  if (repoName === "azure-rest-api-specs-pr") {
    return "Private Preview";
  }
  return isPreview ? "Public Preview" : "GA";
}

/**
 * Determine SDK release type based on preview status.
 * @param isPreview Whether the API version is a preview version
 * @returns SDK release type (beta or stable)
 */
export function getSdkReleaseType(isPreview: boolean): "beta" | "stable" {
  return isPreview ? "beta" : "stable";
}
