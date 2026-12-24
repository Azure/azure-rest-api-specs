import type { IssueComment } from "@azure-tools/github-core/comment";
import type { GitHubScriptArgs } from "@azure-tools/github-core/github";
import { PER_PAGE_MAX } from "../../shared/src/github.ts";
import { escapeMarkdown, inlineCode, link } from "../../shared/src/markdown.ts";

export const SDK_REVIEW_SUMMARY_MARKER = "generated-dotnet-sdk-review-summary";
export const SDK_REVIEW_GENERATION_MARKER = "generated-dotnet-sdk-review-generation";
export const MAX_SUMMARY_FINDINGS = 100;
export const MAX_SUMMARY_BODY_LENGTH = 60_000;

export type SdkReviewGeneration = {
  runNumber: number;
  runAttempt: number;
};

type SourceLocation = {
  file: string;
  line: number;
};

export type PublishableRemediationFinding = {
  reviewIndex: number;
  findingIndex: number;
  severity: string;
  generatedLocation: {
    file: string;
    line: number;
  };
  title: string;
  evidence: string;
  remediation: {
    target: string;
    suggestion: string;
    confidence: string;
    sourceLocation?: SourceLocation;
  };
};

function requirePositiveSafeInteger(value: number, label: string): void {
  if (!Number.isSafeInteger(value) || value < 1) {
    throw new Error(`Invalid ${label}: ${JSON.stringify(value)}`);
  }
}

function requireSdkReviewGeneration(generation: SdkReviewGeneration): void {
  requirePositiveSafeInteger(generation.runNumber, "workflow run number");
  requirePositiveSafeInteger(generation.runAttempt, "workflow run attempt");
}

function compareSdkReviewGenerations(
  left: SdkReviewGeneration,
  right: SdkReviewGeneration,
): number {
  return left.runNumber - right.runNumber || left.runAttempt - right.runAttempt;
}

function buildSdkReviewGenerationMarker(generation: SdkReviewGeneration): string {
  return `<!-- ${SDK_REVIEW_GENERATION_MARKER} run-number=${generation.runNumber} run-attempt=${generation.runAttempt} -->`;
}

function parseSdkReviewGeneration(body: string | undefined): SdkReviewGeneration | undefined {
  if (!body?.includes(SDK_REVIEW_GENERATION_MARKER)) {
    return undefined;
  }
  const match = body.match(
    /<!-- generated-dotnet-sdk-review-generation run-number=(\d+) run-attempt=(\d+) -->/,
  );
  if (!match) {
    throw new Error("Existing generated SDK review comment has an invalid generation marker");
  }
  const generation = {
    runNumber: Number(match[1]),
    runAttempt: Number(match[2]),
  };
  requireSdkReviewGeneration(generation);
  return generation;
}

type ManagedSdkReviewComment = IssueComment & {
  body: string;
  generation: SdkReviewGeneration | undefined;
};

async function listManagedSdkReviewComments(
  { github, context }: GitHubScriptArgs,
  pullNumber: number,
): Promise<ManagedSdkReviewComment[]> {
  const comments = (await github.paginate(github.rest.issues.listComments, {
    owner: context.repo.owner,
    repo: context.repo.repo,
    issue_number: pullNumber,
    per_page: PER_PAGE_MAX,
  })) as IssueComment[];
  return comments
    .filter(
      (comment): comment is IssueComment & { body: string } =>
        comment.user?.login === "github-actions[bot]" &&
        comment.body?.includes(SDK_REVIEW_SUMMARY_MARKER) === true,
    )
    .map((comment) => ({
      ...comment,
      generation: parseSdkReviewGeneration(comment.body),
    }));
}

function compareManagedSdkReviewComments(
  left: ManagedSdkReviewComment,
  right: ManagedSdkReviewComment,
): number {
  if (!left.generation) {
    return right.generation ? -1 : left.id - right.id;
  }
  if (!right.generation) {
    return 1;
  }
  return compareSdkReviewGenerations(left.generation, right.generation) || left.id - right.id;
}

async function deleteSdkReviewComment(
  { github, context, core }: GitHubScriptArgs,
  commentId: number,
): Promise<void> {
  try {
    await github.rest.issues.deleteComment({
      owner: context.repo.owner,
      repo: context.repo.repo,
      comment_id: commentId,
    });
  } catch (error) {
    if (error instanceof Error && "status" in error && error.status === 404) {
      core.info(`Generated SDK review comment ${commentId} was already removed.`);
      return;
    }
    throw error;
  }
}

function truncate(value: string, maximumLength: number): string {
  if (value.length <= maximumLength) {
    return value;
  }
  return `${value.slice(0, maximumLength - 1)}…`;
}

function sanitizeMarkdownText(value: string, maximumLength = 1000): string {
  return truncate(
    escapeMarkdown(value.replace(/\p{Cc}|[\u202A-\u202E\u2066-\u2069]/gu, "").trim()),
    maximumLength,
  );
}

function buildFindingSummary(
  finding: PublishableRemediationFinding,
  headSha: string,
  repositoryUrl: string,
): string {
  const location = finding.remediation.sourceLocation;
  const lines = [
    `- **${sanitizeMarkdownText(finding.title, 300)}**`,
    `  - Severity: ${sanitizeMarkdownText(finding.severity, 20)}; target ${inlineCode(finding.remediation.target)}; confidence ${sanitizeMarkdownText(finding.remediation.confidence, 20)}`,
    `  - Evidence: ${sanitizeMarkdownText(finding.evidence, 1500)}`,
    `  - Suggested change: ${sanitizeMarkdownText(finding.remediation.suggestion, 1000)}`,
    `  - Generated SDK: ${inlineCode(`${finding.generatedLocation.file}:${finding.generatedLocation.line}`)}`,
  ];
  if (location) {
    const encodedPath = location.file.split("/").map(encodeURIComponent).join("/");
    const sourceUrl = `${repositoryUrl}/blob/${headSha}/${encodedPath}#L${location.line}`;
    lines.push(`  - TypeSpec: ${link(inlineCode(`${location.file}:${location.line}`), sourceUrl)}`);
  }
  return lines.join("\n");
}

export function buildSdkReviewSummary(params: {
  findings: PublishableRemediationFinding[];
  validatedFindingCount: number;
  headSha: string;
  repositoryUrl: string;
  workflowRunUrl: string;
}): string {
  const { findings, validatedFindingCount, headSha, repositoryUrl, workflowRunUrl } = params;
  if (findings.length === 0) {
    const result =
      validatedFindingCount === 0
        ? `This run produced no validated findings for commit ${inlineCode(headSha)}.`
        : `This run produced no publishable findings for commit ${inlineCode(headSha)}.`;
    return [
      "## Generated .NET SDK review",
      "",
      result,
      "",
      link("View validated workflow results", workflowRunUrl),
    ].join("\n");
  }

  const lines = [
    "## Generated .NET SDK review",
    "",
    `Reviewed commit ${inlineCode(headSha)}. Validated findings produced by this run are listed below.`,
    "",
  ];
  let displayedFindingCount = 0;
  for (const finding of findings.slice(0, MAX_SUMMARY_FINDINGS)) {
    const block = buildFindingSummary(finding, headSha, repositoryUrl);
    if ([...lines, block].join("\n").length > MAX_SUMMARY_BODY_LENGTH - 250) {
      break;
    }
    lines.push(block);
    displayedFindingCount += 1;
  }
  if (displayedFindingCount < findings.length) {
    lines.push(
      "",
      `${findings.length - displayedFindingCount} additional findings were omitted from this comment.`,
    );
  }
  lines.push("", link("View validated workflow results", workflowRunUrl));
  return lines.join("\n");
}

export function buildSdkReviewFailureSummary(headSha: string, workflowRunUrl: string): string {
  return [
    "## Generated .NET SDK review",
    "",
    `The review did not finish for commit ${inlineCode(headSha)}, so no new findings were published.`,
    "",
    `Rerun the SDK validation workflow for the current PR head. [Review workflow run](${workflowRunUrl})`,
  ].join("\n");
}

export function buildSdkReviewStaleComparisonSummary(
  headSha: string,
  workflowRunUrl: string,
): string {
  return [
    "## Generated .NET SDK review",
    "",
    `The target branch comparison changed while commit ${inlineCode(headSha)} was being reviewed, so its results were not published.`,
    "",
    `Rerun the SDK validation workflow for the current PR comparison. [Review workflow run](${workflowRunUrl})`,
  ].join("\n");
}

export async function publishSdkReviewSummary(
  { github, context, core }: GitHubScriptArgs,
  pullNumber: number,
  body: string,
  generation: SdkReviewGeneration,
): Promise<boolean> {
  requireSdkReviewGeneration(generation);
  const computedBody = [
    body,
    buildSdkReviewGenerationMarker(generation),
    `<!-- ${SDK_REVIEW_SUMMARY_MARKER} -->`,
  ].join("\n");
  const existingComments = await listManagedSdkReviewComments(
    { github, context, core },
    pullNumber,
  );
  const newestExisting = existingComments.sort(compareManagedSdkReviewComments).at(-1);
  if (
    newestExisting?.generation &&
    compareSdkReviewGenerations(newestExisting.generation, generation) > 0
  ) {
    core.info(
      `Skipping generated SDK review generation ${generation.runNumber}.${generation.runAttempt} because ${newestExisting.generation.runNumber}.${newestExisting.generation.runAttempt} is already published.`,
    );
    return false;
  }

  if (
    newestExisting?.generation &&
    compareSdkReviewGenerations(newestExisting.generation, generation) === 0
  ) {
    if (newestExisting.body !== computedBody) {
      await github.rest.issues.updateComment({
        owner: context.repo.owner,
        repo: context.repo.repo,
        comment_id: newestExisting.id,
        body: computedBody,
      });
    }
    for (const comment of existingComments) {
      if (comment.id !== newestExisting.id) {
        await deleteSdkReviewComment({ github, context, core }, comment.id);
      }
    }
    return true;
  }

  const { data: createdComment } = await github.rest.issues.createComment({
    owner: context.repo.owner,
    repo: context.repo.repo,
    issue_number: pullNumber,
    body: computedBody,
  });
  const refreshedComments = await listManagedSdkReviewComments(
    { github, context, core },
    pullNumber,
  );
  if (!refreshedComments.some((comment) => comment.id === createdComment.id)) {
    refreshedComments.push({
      id: createdComment.id,
      body: computedBody,
      generation,
      user: { login: "github-actions[bot]", type: "Bot" },
    });
  }
  const winningComment = refreshedComments.sort(compareManagedSdkReviewComments).at(-1);
  if (winningComment?.id !== createdComment.id) {
    await deleteSdkReviewComment({ github, context, core }, createdComment.id);
    core.info(
      `Discarded generated SDK review generation ${generation.runNumber}.${generation.runAttempt} because a newer publication won.`,
    );
    return false;
  }
  for (const comment of refreshedComments) {
    if (comment.id !== createdComment.id) {
      await deleteSdkReviewComment({ github, context, core }, comment.id);
    }
  }
  return true;
}
