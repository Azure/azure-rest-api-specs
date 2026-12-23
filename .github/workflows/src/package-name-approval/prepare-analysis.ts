import { spawnSync } from "node:child_process";
import { writeFile } from "node:fs/promises";
import { join } from "node:path";
import type {
  Core,
  GitHubScriptArgs,
  WebhookEvent,
} from "../../../packages/github-core/src/github.ts";
import type { ProjectNamespaceResult } from "./project-reviews.ts";

export async function writePackageNameResults(
  core: Core,
  results: { projects: ProjectNamespaceResult[]; prNumber: number },
): Promise<void> {
  const runnerTemp = process.env.RUNNER_TEMP;
  if (!runnerTemp) throw new Error("RUNNER_TEMP environment variable is required");
  const resultsPath = join(runnerTemp, "package-name-results.json");
  await writeFile(resultsPath, JSON.stringify(results, null, 2));
  core.setOutput("results", "true");
  core.setOutput("results_path", resultsPath);
}

/** Runs before dependency installation, using the same merge-checkout diff as detection. */
export default async function prepareAnalysis({ context, core }: GitHubScriptArgs): Promise<void> {
  const diff = spawnSync(
    "git",
    ["diff", "--quiet", "HEAD^", "HEAD", "--", ":(glob)specification/**/tspconfig.yaml"],
    {
      cwd: process.env.GITHUB_WORKSPACE ?? process.cwd(),
      encoding: "utf8",
      timeout: 60_000,
    },
  );
  if (diff.error) throw diff.error;
  if (diff.status !== 0 && diff.status !== 1) {
    throw new Error(`Unable to check package-name configuration changes: ${diff.stderr}`);
  }
  const requiresAnalysis = diff.status === 1;
  core.setOutput("requires_analysis", requiresAnalysis);
  if (requiresAnalysis) return;

  core.info(
    "No changed tspconfig.yaml files; publishing empty results without installing dependencies",
  );
  const payload = context.payload as WebhookEvent<"pull-request">;
  await writePackageNameResults(core, { projects: [], prNumber: payload.pull_request.number });
}
