import { minimatch } from "minimatch";
import { getChangedFiles } from "../../shared/src/changed-files.ts";
import { inlineCode } from "../../shared/src/markdown.ts";
import { CoreLogger } from "@azure-tools/github-core/core-logger";
import type { GitHubScriptArgs } from "@azure-tools/github-core/github";

const SYNCED_PATHS = [
  ".github/skills/azsdk-common-*",
  ".github/skills/azsdk-common-*/**",
  "eng/common",
  "eng/common/**",
];

interface ProtectedFilesResult {
  conclusion: "success" | "failure";
  title: string;
  summary: string;
}

function matchesAny(file: string, patterns: string[]): boolean {
  // Match hidden files and preserve PowerShell's case-insensitive behavior.
  return patterns.some((pattern) =>
    minimatch(file, pattern, { dot: true, nocase: true, platform: "linux" }),
  );
}

export async function checkProtectedFiles({
  context,
  core,
}: Pick<GitHubScriptArgs, "context" | "core">): Promise<ProtectedFilesResult> {
  if (context.eventName !== "pull_request") {
    throw new Error(`Unsupported event for Protected Files: '${context.eventName}'`);
  }
  const changedFiles = await getChangedFiles({
    // Include both sides of renames so moving a synchronized file still fails.
    gitOptions: ["--no-renames"],
    logger: new CoreLogger(core),
  });
  const syncedFiles = changedFiles.filter((file) => matchesAny(file, SYNCED_PATHS));

  if (syncedFiles.length === 0) {
    core.info("No changes to synchronized files.");
    return {
      conclusion: "success",
      title: "No changes to synchronized files",
      summary: "This PR does not change files synchronized from Azure/azure-sdk-tools.",
    };
  }

  const messages: string[] = [];
  for (const file of syncedFiles) {
    const message = `File '${file}' is synced from Azure/azure-sdk-tools. Remove this change from your PR and make the change in Azure/azure-sdk-tools instead.`;
    core.error(message, { file });
    messages.push(
      `- ${inlineCode(file)}: Synced from Azure/azure-sdk-tools; make the change in that repository.`,
    );
  }
  core.setFailed(
    "Make changes to synchronized files in Azure/azure-sdk-tools. See https://aka.ms/ci-fix#protected-files.",
  );
  return {
    conclusion: "failure",
    title: "Remove changes to synchronized files",
    summary:
      `${messages.join("\n")}\n\n` +
      "See the [Protected Files guide](https://aka.ms/ci-fix#protected-files).",
  };
}
