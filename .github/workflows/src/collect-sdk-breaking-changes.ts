import { mkdir, writeFile } from "node:fs/promises";
import { join } from "node:path";
import { parse } from "yaml";
import { z } from "zod";
import type { GitHubScriptArgs } from "@azure-tools/github-core/github";
import { PER_PAGE_MAX } from "../../shared/src/github.ts";
import { escapeMarkdown } from "@azure-tools/specs-shared/markdown";

const LABEL_PATTERN = /^BreakingChange-(Go|Java|JavaScript|Python|Net|\.Net|DotNet|Rust)-Sdk$/;
const SUPPRESSION_SCHEMA = z.object({
  suppressions: z.record(
    z.string(),
    z.array(z.object({ package: z.string(), "breaking-changes": z.array(z.string()) })),
  ),
});
const SDK_REPOSITORIES: Record<string, string> = {
  Go: "azure-sdk-for-go",
  Java: "azure-sdk-for-java",
  JavaScript: "azure-sdk-for-js",
  Python: "azure-sdk-for-python",
  Net: "azure-sdk-for-net",
  ".Net": "azure-sdk-for-net",
  DotNet: "azure-sdk-for-net",
  Rust: "azure-sdk-for-rust",
};

interface ReportComment {
  body?: string | null;
  html_url: string;
  updated_at: string;
  user: { login: string } | null;
}

interface FileEvidence {
  path: string;
  previousPath?: string;
  status: string;
  patch: string | null;
}

interface Suppression {
  path: string;
  sdkRepository: string;
  package: string;
  breakingChange: string;
}

interface Change {
  id: string;
  breakingChange: string;
  category: string;
  suggestedFix: string;
  typespecProject: string;
  sdkPackage: string;
  finalAction: "suppress" | "mitigate" | "unknown";
  evidence: string[];
}

interface LanguageReport {
  language: string;
  analysis: { url: string; updatedAt: string; headSha: string | null; body: string } | null;
  mitigationProposal: { url: string; updatedAt: string; body: string } | null;
  changes: Change[];
}

interface PullReport {
  number: number;
  url: string;
  title: string;
  state: string;
  merged: boolean;
  updatedAt: string;
  headSha: string;
  labels: string[];
  historicalLabels: string[];
  languages: LanguageReport[];
  newSuppressions: Suppression[];
  typespecChanges: FileEvidence[];
  suppressionChanges: FileEvidence[];
  limitations: string[];
}

// Published report cells escape pipes; splitting on every pipe would corrupt SDK signatures.
function tableCells(line: string): string[] {
  return line
    .replace(/\\\|/g, "&#124;")
    .split("|")
    .slice(1, -1)
    .map((cell) =>
      cell
        .trim()
        .replace(/&#(?:x([0-9a-f]+)|([0-9]+));/gi, (_, hex: string, decimal: string) =>
          String.fromCodePoint(Number.parseInt(hex ?? decimal, hex ? 16 : 10)),
        )
        .replace(/\\([\\`*_{}[\]()#+.!|<>-])/g, "$1"),
    );
}

export function extractAnalysisChanges(body: string): Change[] {
  const changes: Change[] = [];
  let typespecProject = "";
  let sdkPackage = "";
  let inTable = false;
  for (const line of body.split("\n")) {
    const project = /^\*\*Typespec Project:\*\*\s*(.+)$/i.exec(line);
    const pkg = /^\*\*SDK Package:\*\*\s*(.*)$/.exec(line);
    if (project) typespecProject = project[1].trim();
    if (pkg) sdkPackage = pkg[1].trim();
    if (!line.startsWith("|")) {
      inTable = false;
      continue;
    }
    const cells = tableCells(line);
    if (cells[0] === "ID" && cells[2] === "Category") {
      inTable = true;
      continue;
    }
    if (!inTable || cells.length !== 4 || /^[-:]+$/.test(cells[0]) || cells[0] === "-") {
      continue;
    }
    changes.push({
      id: cells[0],
      breakingChange: cells[1],
      category: cells[2],
      suggestedFix: cells[3],
      typespecProject,
      sdkPackage,
      finalAction: "unknown",
      evidence: [],
    });
  }
  return changes;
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
        })),
      ),
    );
  };
  const previous = new Set(entries(before).map((entry) => JSON.stringify(entry)));
  return entries(after).filter((entry) => !previous.has(JSON.stringify(entry)));
}

function normalizeCode(code: string): string {
  return code.replace(/\s+/g, "");
}

export function resolveChanges(
  changes: Change[],
  language: string,
  suppressions: Suppression[],
  files: FileEvidence[],
): Change[] {
  return changes.map((change) => {
    const suppression = suppressions.find(
      (entry) =>
        entry.sdkRepository === SDK_REPOSITORIES[language] &&
        entry.package === change.sdkPackage &&
        entry.path === `${change.typespecProject}/sdk-suppressions.yaml` &&
        entry.breakingChange === change.breakingChange,
    );
    if (suppression) {
      return { ...change, finalAction: "suppress", evidence: [suppression.path] };
    }

    // Only attribute a mitigation when the analysis names a complete customization statement
    // that was actually added. Other TypeSpec edits remain candidates, not confirmed fixes.
    const statements = change.suggestedFix.match(/@@[A-Za-z]\w*\([^;]*\);/g) ?? [];
    const matchingFiles = files.filter(
      (file) =>
        file.path.startsWith(`${change.typespecProject}/`) &&
        file.patch !== null &&
        file.status !== "removed",
    );
    const additions = matchingFiles.map((file) => ({
      path: file.path,
      statements: (
        file.patch
          ?.split("\n")
          .filter((line) => line.startsWith("+") && !line.startsWith("+++"))
          .map((line) => line.slice(1))
          .join("\n")
          .replace(/\/\*[\s\S]*?\*\//g, "")
          .replace(/\/\/[^\n]*/g, "")
          .match(/^[ \t]*@@[A-Za-z]\w*\([^;]*\);/gm) ?? []
      ).map(normalizeCode),
    }));
    if (
      statements.length > 0 &&
      statements.every((statement) =>
        additions.some((file) => file.statements.includes(normalizeCode(statement))),
      )
    ) {
      return {
        ...change,
        finalAction: "mitigate",
        evidence: additions
          .filter((file) =>
            statements.some((statement) => file.statements.includes(normalizeCode(statement))),
          )
          .map((file) => file.path),
      };
    }
    return change;
  });
}

function latestReport(comments: ReportComment[], stage: string, language: string) {
  const aliases = language === "JavaScript" ? ["JavaScript", "Js"] : [language];
  return comments
    .filter(
      (comment) =>
        comment.user?.login === "github-actions[bot]" &&
        aliases.some((alias) => {
          const command = `/azsdk sdk-breaking-${stage} ${alias}`;
          return (
            comment.body?.startsWith(`${command}\n`) && comment.body.includes(`<!-- ${command} -->`)
          );
        }),
    )
    .sort((a, b) => b.updated_at.localeCompare(a.updated_at))[0];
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

export function renderCollection(pulls: PullReport[], since: string, until: string): string {
  const lines = [
    "# SDK breaking-change collection",
    "",
    `PRs updated between ${since} and ${until} (UTC). Collected ${pulls.length} PRs.`,
    "",
    "Resolution is inferred from the full PR diff, not only the last 24 hours. It is not SDK validation or approval. Unknown means the available evidence cannot attribute a final action to that change.",
    "",
  ];
  for (const pull of pulls) {
    lines.push(
      `## [PR #${pull.number}](${pull.url}): ${escapeMarkdown(pull.title)}`,
      "",
      `State: ${pull.merged ? "merged" : pull.state}. Head: \`${pull.headSha}\`.`,
      "",
    );
    for (const report of pull.languages) {
      lines.push(`### ${escapeMarkdown(report.language)}`, "");
      if (report.analysis) lines.push(`[Analysis](${report.analysis.url})`, "");
      if (report.mitigationProposal) {
        lines.push(
          `[Proposed mitigation (not proof of application)](${report.mitigationProposal.url})`,
          "",
        );
      }
      lines.push(
        "| ID | Breaking change | Category | Analysis / suggested fix | Final action | Evidence |",
        "| --- | --- | --- | --- | --- | --- |",
      );
      for (const change of report.changes) {
        lines.push(
          `| ${[change.id, change.breakingChange, change.category, change.suggestedFix, change.finalAction, change.evidence.join(", ")].map(escapeMarkdown).join(" | ")} |`,
        );
      }
      if (report.changes.length === 0) lines.push("", "No structured analysis rows available.");
      lines.push("");
    }
    for (const file of [...pull.suppressionChanges, ...pull.typespecChanges]) {
      const patch = file.patch ?? "Patch unavailable; inspect the PR file.";
      const fence = "`".repeat(
        Math.max(3, ...[...patch.matchAll(/`+/g)].map((match) => match[0].length + 1)),
      );
      lines.push(`### ${escapeMarkdown(file.path)}`, "", `${fence}diff`, patch, fence, "");
    }
    lines.push("**Limitations:**", ...pull.limitations.map((limitation) => `- ${limitation}`), "");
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

  const pulls: PullReport[] = [];
  for (const candidate of candidates) {
    const labels = candidate.labels.flatMap((label) => (label.name ? [label.name] : []));
    const events = await github.paginate(github.rest.issues.listEvents, {
      ...context.repo,
      issue_number: candidate.number,
      per_page: PER_PAGE_MAX,
    });
    const historicalLabels = [
      ...new Set(
        events.flatMap((event) =>
          (event.event === "labeled" || event.event === "unlabeled") &&
          "label" in event &&
          event.label?.name
            ? [event.label.name]
            : [],
        ),
      ),
    ].filter((label) => LABEL_PATTERN.test(label));
    const languages = [
      ...new Set(
        [...labels, ...historicalLabels].flatMap((label) => {
          const match = LABEL_PATTERN.exec(label);
          return match ? [match[1]] : [];
        }),
      ),
    ];
    if (languages.length === 0) continue;
    core.info(`Collecting SDK breaking-change evidence for PR #${candidate.number}`);
    const { data: pull } = await github.rest.pulls.get({
      ...context.repo,
      pull_number: candidate.number,
    });
    const [comments, files] = await Promise.all([
      github.paginate(github.rest.issues.listComments, {
        ...context.repo,
        issue_number: candidate.number,
        per_page: PER_PAGE_MAX,
      }),
      github.paginate(github.rest.pulls.listFiles, {
        ...context.repo,
        pull_number: candidate.number,
        per_page: PER_PAGE_MAX,
      }),
    ]);
    if (files.length >= 3000)
      throw new Error(`PR #${pull.number} reaches GitHub's file-list limit.`);
    const evidence = files.map((file) => ({
      path: file.filename,
      previousPath: file.previous_filename,
      status: file.status,
      patch: file.patch ?? null,
    }));
    const typespecChanges = evidence.filter(
      (file) => file.path.startsWith("specification/") && file.path.endsWith(".tsp"),
    );
    const suppressionChanges = evidence.filter((file) =>
      file.path.endsWith("/sdk-suppressions.yaml"),
    );
    const newSuppressions: Suppression[] = [];
    if (suppressionChanges.some((file) => file.status !== "removed")) {
      const { data: comparison } = await github.rest.repos.compareCommitsWithBasehead({
        ...context.repo,
        basehead: `${pull.base.sha}...${pull.head.sha}`,
        per_page: 1,
      });
      for (const file of suppressionChanges.filter((file) => file.status !== "removed")) {
        const [before, after] = await Promise.all([
          file.status === "added"
            ? Promise.resolve("")
            : readRepositoryFile(
                github,
                context.repo,
                file.previousPath ?? file.path,
                comparison.merge_base_commit.sha,
              ),
          readRepositoryFile(github, context.repo, file.path, pull.head.sha),
        ]);
        newSuppressions.push(...addedSuppressions(file.path, before, after));
      }
    }
    const reports = languages.map((language): LanguageReport => {
      const analysis = latestReport(comments, "analysis", language);
      const proposal = latestReport(comments, "mitigate", language);
      const body = analysis?.body ?? "";
      return {
        language,
        analysis: analysis
          ? {
              url: analysis.html_url,
              updatedAt: analysis.updated_at,
              headSha:
                /<!-- sdk-breaking-change-head-sha: ([a-f0-9]{40}) -->/i.exec(body)?.[1] ?? null,
              body,
            }
          : null,
        mitigationProposal: proposal
          ? {
              url: proposal.html_url,
              updatedAt: proposal.updated_at,
              body: proposal.body ?? "",
            }
          : null,
        changes: resolveChanges(
          extractAnalysisChanges(body),
          language,
          newSuppressions,
          typespecChanges,
        ),
      };
    });
    const limitations = [
      "Comments may have been overwritten by later analysis runs; unavailable historical reports cannot be reconstructed.",
      "TypeSpec diffs include all PR edits, including changes unrelated to SDK compatibility.",
      "Mitigate means a customization statement from the analysis was added, not that regeneration confirmed compatibility.",
      "Suppress means an exact reported breaking change was newly listed in the project/package/language suppression file; approval is not implied.",
    ];
    if (reports.some((report) => !report.analysis || report.changes.length === 0)) {
      limitations.push(
        "One or more languages have no usable structured analysis; their resolution is unknown.",
      );
    }
    if (evidence.some((file) => file.patch === null)) {
      limitations.push(
        "GitHub omitted one or more patches; customization attribution may be incomplete.",
      );
    }
    const { data: livePull } = await github.rest.pulls.get({
      ...context.repo,
      pull_number: candidate.number,
    });
    if (livePull.head.sha !== pull.head.sha || livePull.base.sha !== pull.base.sha) {
      throw new Error(
        `PR #${pull.number} changed during collection; rerun for consistent evidence.`,
      );
    }
    pulls.push({
      number: pull.number,
      url: pull.html_url,
      title: pull.title,
      state: pull.state,
      merged: pull.merged,
      updatedAt: pull.updated_at,
      headSha: pull.head.sha,
      labels,
      historicalLabels,
      languages: reports,
      newSuppressions,
      typespecChanges,
      suppressionChanges,
      limitations,
    });
  }
  const markdown = renderCollection(pulls, since, until);
  await mkdir(outputDirectory, { recursive: true });
  await Promise.all([
    writeFile(
      join(outputDirectory, "sdk-breaking-changes.json"),
      JSON.stringify(
        {
          schemaVersion: 1,
          since,
          until,
          pullRequests: pulls,
        },
        null,
        2,
      ),
    ),
    writeFile(join(outputDirectory, "sdk-breaking-changes.md"), markdown),
  ]);
  await core.summary
    .addRaw(
      `Collected ${pulls.length} SDK breaking-change PRs updated in the past 24 hours. Download the JSON and Markdown artifact for analysis, resolutions, and customization diffs.`,
    )
    .write();
}
