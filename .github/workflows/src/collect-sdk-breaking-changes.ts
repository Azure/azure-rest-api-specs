import { mkdir, writeFile } from "node:fs/promises";
import { join, posix } from "node:path";
import { parse } from "yaml";
import { z } from "zod";
import type { GitHubScriptArgs } from "@azure-tools/github-core/github";
import { PER_PAGE_MAX } from "../../shared/src/github.ts";
import { escapeMarkdown } from "@azure-tools/specs-shared/markdown";
import {
  classifySuppression,
  clientCustomizationChanges,
  sdkLanguage,
} from "./classify-sdk-resolutions.ts";
import type { ClientCustomization } from "./classify-sdk-resolutions.ts";

const LABEL_PATTERN = /^BreakingChange-(Go|Java|JavaScript|Python|Net|\.Net|DotNet|Rust)-Sdk$/;
const SUPPRESSION_FILENAME = "sdk-suppressions.yaml";
const SUPPRESSION_SCHEMA = z.object({
  suppressions: z.record(
    z.string(),
    z.array(z.object({ package: z.string(), "breaking-changes": z.array(z.string()) })),
  ),
});

interface Suppression {
  path: string;
  sdkRepository: string;
  package: string;
  breakingChange: string;
  language: string;
  kind: string;
  action: "suppress";
}

interface PullReport {
  number: number;
  url: string;
  title: string;
  state: string;
  merged: boolean;
  headSha: string;
  newSuppressions: Suppression[];
  clientCustomizations: ClientCustomization[];
}

export function addedSuppressions(path: string, before: string, after: string): Suppression[] {
  const entries = (content: string): Suppression[] => {
    if (!content.trim()) return [];
    const document = SUPPRESSION_SCHEMA.parse(parse(content));
    return Object.entries(document.suppressions).flatMap(([sdkRepository, packages]) =>
      packages.flatMap((pkg) =>
        pkg["breaking-changes"].map((breakingChange) => ({
          path,
          sdkRepository,
          package: pkg.package,
          breakingChange,
          language: sdkLanguage(sdkRepository),
          kind: classifySuppression(breakingChange),
          action: "suppress" as const,
        })),
      ),
    );
  };
  const seen = new Set(entries(before).map((entry) => JSON.stringify(entry)));
  return entries(after).filter((entry) => {
    const key = JSON.stringify(entry);
    if (seen.has(key)) return false;
    seen.add(key);
    return true;
  });
}

async function readRepositoryFile(
  github: GitHubScriptArgs["github"],
  repo: GitHubScriptArgs["context"]["repo"],
  path: string,
  ref: string,
): Promise<string> {
  const { data } = await github.rest.repos.getContent({ ...repo, path, ref });
  if (Array.isArray(data) || data.type !== "file" || data.encoding !== "base64") {
    throw new Error(`Expected inline file content for ${path} at ${ref}`);
  }
  return Buffer.from(data.content, "base64").toString("utf8");
}

function renderCollection(
  pulls: PullReport[],
  scanned: number,
  since: string,
  until: string,
): string {
  const lines = [
    "# SDK breaking-change resolutions",
    "",
    `Checked ${scanned} SDK breaking-change PRs updated between ${since} and ${until} (UTC).`,
    "",
    `Found ${pulls.length} PRs with new suppression entries or client customizations. Changes are compared against the PR merge base. Suppressions do not imply approval, and customizations are inferred mitigation candidates, not validated SDK fixes.`,
    "",
  ];
  for (const pull of pulls) {
    lines.push(
      `## [PR #${pull.number}](${pull.url}): ${escapeMarkdown(pull.title)}`,
      "",
      `State: ${pull.merged ? "merged" : pull.state}. Head: \`${pull.headSha}\`.`,
      "",
      "### Suppressed breaking changes",
      "",
      "| Language | Kind | File | Package | Breaking change |",
      "| --- | --- | --- | --- | --- |",
    );
    for (const entry of pull.newSuppressions) {
      const cells = [entry.language, entry.kind, entry.path, entry.package, entry.breakingChange];
      lines.push(
        `| ${cells.map((cell) => escapeMarkdown(cell.replace(/\s*\r?\n\s*/g, " "))).join(" | ")} |`,
      );
    }
    if (pull.newSuppressions.length === 0) lines.push("", "No new SDK suppressions.");
    lines.push("", "### Inferred mitigation customizations", "");
    for (const change of pull.clientCustomizations) {
      lines.push(
        `**${escapeMarkdown(change.kind)}** (${escapeMarkdown(change.changeType)}): ${escapeMarkdown(change.languages.join(", "))}`,
        "",
        `File: \`${change.path}\`; target: ${escapeMarkdown(change.target)}; scope: ${escapeMarkdown(change.scope ?? "unscoped")}.`,
        "",
      );
      for (const [label, code] of [
        ["Before", change.beforeCode],
        ["After", change.code],
      ]) {
        if (!code) continue;
        const fence = "`".repeat(
          Math.max(3, ...[...code.matchAll(/`+/g)].map((match) => match[0].length + 1)),
        );
        lines.push(`**${label}:**`, "", `${fence}typespec`, code, fence, "");
      }
    }
    if (pull.clientCustomizations.length === 0) lines.push("No client customizations.");
    lines.push("");
  }
  return lines.join("\n");
}

export async function collectSdkBreakingChanges({
  github,
  context,
  core,
  outputDirectory,
  now = new Date(),
}: GitHubScriptArgs & { outputDirectory: string; now?: Date }): Promise<void> {
  const until = now.toISOString();
  const since = new Date(now.getTime() - 24 * 60 * 60 * 1000).toISOString();
  const query = `repo:${context.repo.owner}/${context.repo.repo} is:pr updated:${since}..${until}`;
  const candidates: { number: number; labels: { name?: string }[] }[] = [];
  for (let page = 1; ; page++) {
    const { data } = await github.rest.search.issuesAndPullRequests({
      q: query,
      sort: "updated",
      order: "desc",
      per_page: PER_PAGE_MAX,
      page,
    });
    if (data.incomplete_results || data.total_count > 1000) {
      throw new Error(
        "GitHub search is incomplete or exceeds 1,000 PRs; collection would be partial.",
      );
    }
    candidates.push(...data.items);
    if (candidates.length >= data.total_count) break;
    if (data.items.length === 0)
      throw new Error("GitHub search ended before all PRs were returned.");
  }

  let scanned = 0;
  const pulls: PullReport[] = [];
  for (const candidate of candidates) {
    if (!candidate.labels.some(({ name }) => name && LABEL_PATTERN.test(name))) {
      const events = await github.paginate(github.rest.issues.listEvents, {
        ...context.repo,
        issue_number: candidate.number,
        per_page: PER_PAGE_MAX,
      });
      if (
        !events.some(
          (event) =>
            (event.event === "labeled" || event.event === "unlabeled") &&
            "label" in event &&
            event.label?.name &&
            LABEL_PATTERN.test(event.label.name),
        )
      )
        continue;
    }
    scanned++;
    const params = { ...context.repo, pull_number: candidate.number };
    const { data: pull } = await github.rest.pulls.get(params);
    const files = await github.paginate(github.rest.pulls.listFiles, {
      ...params,
      per_page: PER_PAGE_MAX,
    });
    if (files.length >= 3000)
      throw new Error(`PR #${pull.number} reaches GitHub's file-list limit.`);
    const { data: livePull } = await github.rest.pulls.get(params);
    if (livePull.head.sha !== pull.head.sha || livePull.base.sha !== pull.base.sha) {
      throw new Error(
        `PR #${pull.number} changed during collection; rerun for consistent evidence.`,
      );
    }
    const suppressionFiles = files.filter(
      (file) => posix.basename(file.filename) === SUPPRESSION_FILENAME && file.status !== "removed",
    );
    const clientFiles = files.filter((file) => posix.basename(file.filename) === "client.tsp");
    const resolutionFiles = [...suppressionFiles, ...clientFiles];
    if (resolutionFiles.length === 0) continue;
    core.info(`Checking SDK suppressions and client customizations for PR #${pull.number}`);
    const mergeBase = resolutionFiles.every(
      (file) =>
        file.status === "added" ||
        (file.previous_filename &&
          posix.basename(file.previous_filename) !== posix.basename(file.filename)),
    )
      ? null
      : (
          await github.rest.repos.compareCommitsWithBasehead({
            ...context.repo,
            basehead: `${pull.base.sha}...${pull.head.sha}`,
            per_page: 1,
          })
        ).data.merge_base_commit.sha;
    const newSuppressions: Suppression[] = [];
    const clientCustomizations: ClientCustomization[] = [];
    for (const file of resolutionFiles) {
      const previousPath = file.previous_filename ?? file.filename;
      const [before, after] = await Promise.all([
        mergeBase &&
        file.status !== "added" &&
        posix.basename(previousPath) === posix.basename(file.filename)
          ? readRepositoryFile(github, context.repo, previousPath, mergeBase)
          : Promise.resolve(""),
        file.status === "removed"
          ? Promise.resolve("")
          : readRepositoryFile(github, context.repo, file.filename, pull.head.sha),
      ]);
      if (posix.basename(file.filename) === SUPPRESSION_FILENAME) {
        newSuppressions.push(...addedSuppressions(file.filename, before, after));
      } else {
        clientCustomizations.push(...clientCustomizationChanges(file.filename, before, after));
      }
    }
    if (newSuppressions.length === 0 && clientCustomizations.length === 0) continue;
    pulls.push({
      number: pull.number,
      url: pull.html_url,
      title: pull.title,
      state: pull.state,
      merged: pull.merged,
      headSha: pull.head.sha,
      newSuppressions,
      clientCustomizations,
    });
  }
  await mkdir(outputDirectory, { recursive: true });
  await Promise.all([
    writeFile(
      join(outputDirectory, "sdk-breaking-changes.json"),
      JSON.stringify(
        { schemaVersion: 3, since, until, scannedPullRequests: scanned, pullRequests: pulls },
        null,
        2,
      ),
    ),
    writeFile(
      join(outputDirectory, "sdk-breaking-changes.md"),
      renderCollection(pulls, scanned, since, until),
    ),
  ]);
  await core.summary
    .addRaw(
      `Checked ${scanned} SDK breaking-change PRs. Found ${pulls.length} PRs with new suppression entries or client customizations.`,
    )
    .write();
}
