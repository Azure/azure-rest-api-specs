import { extractInputs } from "@azure-tools/github-core/context";
import type { Core, GitHub, GitHubScriptArgs, WebhookEvent } from "@azure-tools/github-core/github";
import {
  ALLOWED_BOT_LOGINS,
  evaluatePackageNameAuthorization,
  loadPackageNamePolicy,
  type PackageNamePolicy,
} from "./policy.ts";
import { createApproversConfig } from "./approvers.ts";
import { buildUnauthorizedApplyComment } from "../label-policy-comments.ts";
import { removeLabelIfPresent } from "@azure-tools/github-core/label";
import { ANALYSIS_REQUIRED_MARKER, getReviewComment } from "./project-reviews.ts";
import { PER_PAGE_MAX } from "../../../shared/src/github.ts";

export type ValidateContext = {
  github: GitHub;
  core: Core;
  approversConfig: import("./approvers.ts").ApproversConfig;
  owner: string;
  repo: string;
  targetLabel: string;
  actor: string;
  prNumber: number;
  isMgmt: boolean;
};

/**
 * Get all authorized approvers as a flat list.
 */
export function getAllApprovers(
  approversConfig: import("./approvers.ts").ApproversConfig,
): string[] {
  const mgmtApprovers = approversConfig["management-plane"]?.all ?? [];

  const dpValues: string[][] = Object.values(approversConfig["data-plane"] ?? {});
  return [...new Set([...mgmtApprovers, ...dpValues.flat()])];
}

/**
 * Handle unlabeled event: re-apply pending labels if removed by unauthorized user.
 */
async function handleUnlabeled({
  github,
  core,
  approversConfig,
  owner,
  repo,
  targetLabel,
  actor,
  prNumber,
}: ValidateContext): Promise<boolean> {
  const isNamespacePending =
    targetLabel.startsWith("package-name-") && targetLabel.endsWith("-pending");
  if (!isNamespacePending && targetLabel !== "package-name-review-required") {
    core.info(`${targetLabel} is not a namespace label, skipping`);
    return false;
  }

  if (ALLOWED_BOT_LOGINS.includes(actor)) {
    core.info(`${actor} is a trusted bot, allowing label removal`);
    return false;
  }

  const allApprovers: string[] = getAllApprovers(approversConfig);
  const actorLower = actor.toLowerCase();
  if (allApprovers.some((u) => u.toLowerCase() === actorLower)) {
    core.info(`${actor} is an authorized approver, allowing label removal`);
    return false;
  }

  core.warning(`${actor} is not authorized to remove ${targetLabel}, re-applying`);

  await github.rest.issues.addLabels({
    owner,
    repo,
    issue_number: prNumber,
    labels: [targetLabel],
  });

  await github.rest.issues.createComment({
    owner,
    repo,
    issue_number: prNumber,
    body: `⚠️ @${actor} is not authorized to remove \`${targetLabel}\`. Only authorized namespace approvers can remove namespace labels.\n\nLabel has been re-applied.`,
  });
  return true;
}

/**
 * Handle labeled event: validate approval labels from authorized approvers.
 */
async function handleLabeled({
  github,
  core,
  owner,
  repo,
  targetLabel,
  actor,
  prNumber,
  isMgmt,
  labels,
  packageNamePolicy,
}: ValidateContext & { labels: string[]; packageNamePolicy: PackageNamePolicy }): Promise<boolean> {
  let langsToApprove: string[];

  if (targetLabel === "package-name-approved-all") {
    // package-name-approved-all is a shortcut for management-plane only.
    // On mgmt PRs, a single label approves all pending languages at once.
    // Authorization is enforced synchronously below.
    // before any approval side effect runs.
    if (!isMgmt) {
      await github.rest.issues.removeLabel({
        owner,
        repo,
        issue_number: prNumber,
        name: targetLabel,
      });
      await github.rest.issues.createComment({
        owner,
        repo,
        issue_number: prNumber,
        body: `⚠️ \`package-name-approved-all\` is only available on management-plane PRs. Use per-language \`package-name-<lang>-approved\` labels instead.\n\nLabel removed.`,
      });
      return true;
    }

    langsToApprove = labels
      .filter((label) => label.startsWith("package-name-") && label.endsWith("-pending"))
      .map((label) => label.replace("package-name-", "").replace("-pending", ""));
  } else {
    const match = targetLabel.match(/^package-name-(\w+)-approved$/);
    if (!match) {
      core.info(`${targetLabel} is not a namespace approval label`);
      return false;
    }

    // Authorization is enforced synchronously below.
    // before any approval side effect, so an unauthorized label cannot green the
    // status even briefly. check-label.js (protected-labels) still removes the label
    // independently as defense in depth; correctness no longer depends on its timing.
    const lang = match[1];
    langsToApprove = [lang];
  }

  const authorization = evaluatePackageNameAuthorization({
    policy: packageNamePolicy,
    labelName: targetLabel,
    actor,
    plane: isMgmt ? "management-plane" : "data-plane",
  });
  if (
    authorization.status !== "authorized" &&
    authorization.status !== "trusted-bot" &&
    authorization.status !== "plane-unprotected"
  ) {
    core.warning(`${actor} is not authorized to apply ${targetLabel}, removing`);
    await removeLabelIfPresent(github, owner, repo, prNumber, targetLabel);
    // Explain the removal so the approver is not left guessing (#46787). Only the
    // "unauthorized" status carries a concrete approver list; "unprotected" means the
    // label is absent from protected-labels.yml (fail-closed with no known approvers),
    // so keep that path silent rather than posting an empty "Only  can apply" message.
    if (authorization.status === "unauthorized") {
      await github.rest.issues.createComment({
        owner,
        repo,
        issue_number: prNumber,
        body: buildUnauthorizedApplyComment({
          actor,
          labelName: targetLabel,
          authorizedUsers: authorization.authorizedUsers,
        }),
      });
    }
    return true;
  }

  const comments = await github.paginate(github.rest.issues.listComments, {
    owner,
    repo,
    issue_number: prNumber,
    per_page: PER_PAGE_MAX,
  });
  const botComment = getReviewComment(comments);
  if (botComment.body?.split("\n").includes(ANALYSIS_REQUIRED_MARKER)) {
    core.warning("Fresh package-name analysis is required before accepting approvals");
    return false;
  }

  core.info(`Approving languages: ${langsToApprove.join(", ")} by ${actor}`);

  for (const lang of langsToApprove) {
    // Add approved label before removing pending to avoid status check timing gap (#4)
    if (targetLabel === "package-name-approved-all") {
      const approvedLabel = `package-name-${lang}-approved`;
      await github.rest.issues.addLabels({
        owner,
        repo,
        issue_number: prNumber,
        labels: [approvedLabel],
      });
    }

    await removeLabelIfPresent(github, owner, repo, prNumber, `package-name-${lang}-pending`);
  }

  const { data: currentPR } = await github.rest.pulls.get({
    owner,
    repo,
    pull_number: prNumber,
  });

  const currentLabels: string[] = currentPR.labels.map(
    (label: { name?: string }) => label.name ?? "",
  );
  const pendingLabels = currentLabels.filter(
    (label: string) => label.startsWith("package-name-") && label.endsWith("-pending"),
  );

  if (botComment.id !== undefined && botComment.body) {
    // Update comment table using structural parsing (split by | to find Status column)
    // rather than fragile regex that breaks when status text changes.
    const lines = botComment.body.split("\n");
    const langsToUpdate = new Set(langsToApprove.map((l) => l.toLowerCase()));

    // Also update any other languages that have approved labels but may have been
    // missed due to concurrent workflow runs (race condition between label events).
    const approvedLangs = labels
      .filter((label) => label.startsWith("package-name-") && label.endsWith("-approved"))
      .map((label) => label.replace("package-name-", "").replace("-approved", ""))
      .filter((lang) => lang !== "approved" && lang !== "all");
    const langsToReconcile = new Set(approvedLangs.map((l) => l.toLowerCase()));

    for (let i = 0; i < lines.length; i++) {
      const cells = lines[i].split("|");
      // Table rows have format: "" | Language | Package | Namespace | Format | Status | Approvers | ""
      if (cells.length < 7) continue;
      const langCell = cells[1].trim().toLowerCase();
      const statusCell = cells[5];
      if (!statusCell || statusCell.includes("Approved")) continue;

      if (langsToUpdate.has(langCell)) {
        cells[5] = ` ✅ Approved by @${actor} `;
        lines[i] = cells.join("|");
      } else if (langsToReconcile.has(langCell)) {
        cells[5] = ` ✅ Approved `;
        lines[i] = cells.join("|");
      }
    }

    const body = lines.join("\n");
    await github.rest.issues.updateComment({
      owner,
      repo,
      comment_id: botComment.id,
      body,
    });
  }

  if (pendingLabels.length === 0) {
    core.info("All namespaces approved!");
    await removeLabelIfPresent(github, owner, repo, prNumber, "package-name-review-required");
    await github.rest.issues.addLabels({
      owner,
      repo,
      issue_number: prNumber,
      labels: ["package-name-approved"],
    });

    // Only post the approval comment if one doesn't already exist (avoids duplicates
    // when multiple per-language labels are applied in quick succession)
    const approvalCommentExists = comments.some(
      (comment: { user?: { type?: string } | null; body?: string }) =>
        comment.user?.type === "Bot" &&
        (comment.body?.includes("## \u2705 Package Name Approved") ?? false),
    );
    if (!approvalCommentExists) {
      await github.rest.issues.createComment({
        owner,
        repo,
        issue_number: prNumber,
        body: "## \u2705 Package Name Approved\n\nAll required package name approvals received. This PR is clear to merge from a package name perspective.",
      });
    }
  }
  return true;
}

export type LabelChange = {
  github: GitHub;
  core: Core;
  owner: string;
  repo: string;
  prNumber: number;
  action: "labeled" | "unlabeled";
  targetLabel: string;
  actor: string;
  /** PR labels after the change. */
  labels: string[];
  packageNamePolicy: PackageNamePolicy;
};

/**
 * Validate one package-name label change against the approver policy: revert unauthorized
 * changes and apply the side effects of authorized approvals.
 */
export async function validateLabelChange({
  github,
  core,
  owner,
  repo,
  prNumber,
  action,
  targetLabel,
  actor,
  labels,
  packageNamePolicy,
}: LabelChange): Promise<boolean> {
  const approversConfig = createApproversConfig(packageNamePolicy);
  // Plane from resource-manager (self-healing), not the add-only "Mgmt" label (#46785).
  const isMgmt = labels.includes("resource-manager");

  if (action === "unlabeled") {
    return await handleUnlabeled({
      github,
      core,
      approversConfig,
      owner,
      repo,
      targetLabel,
      actor,
      prNumber,
      isMgmt,
    });
  }

  if (!labels.includes("package-name-review-required")) {
    core.info("No namespace review, skipping");
    return false;
  }

  // Plane is derived from the labels summarize-checks reconciles (resource-manager /
  // data-plane). If neither is present, the plane is unknown: defer rather than defaulting
  // to data-plane, otherwise a data-plane approver could consume approvals on a PR that is
  // actually management (before resource-manager lands, only the add-only "Mgmt" may exist).
  // Mirrors check-label's tri-state skip (#46785).
  if (!isMgmt && !labels.includes("data-plane")) {
    core.info("Plane not yet reconciled (no resource-manager/data-plane label), skipping");
    return false;
  }

  return await handleLabeled({
    github,
    core,
    approversConfig,
    owner,
    repo,
    targetLabel,
    actor,
    prNumber,
    isMgmt,
    labels,
    packageNamePolicy,
  });
}

/**
 * Validate namespace label changes by authorized approvers.
 * Handles both labeled (approval) and unlabeled (guard against unauthorized removal).
 */
export default async function validateApproval({ github, context, core }: GitHubScriptArgs) {
  const packageNamePolicy = await loadPackageNamePolicy();
  const { owner, repo, issue_number } = await extractInputs(github, context, core);
  const payload = context.payload as WebhookEvent<"pull-request", "labeled" | "unlabeled">;

  const targetLabel = payload.label?.name;
  if (!targetLabel) {
    throw new Error("Pull request label event is missing a label name.");
  }

  await validateLabelChange({
    github,
    core,
    owner,
    repo,
    prNumber: issue_number,
    action: payload.action,
    targetLabel,
    actor: payload.sender.login,
    labels: payload.pull_request.labels.map((label: { name: string }) => label.name),
    packageNamePolicy,
  });
}
