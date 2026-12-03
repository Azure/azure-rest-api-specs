import type { SuppressionChange, SuppressionRecord } from "./types.ts";

/**
 * The origin of a suppression within the diff: newly added in the PR, or an existing
 * suppression whose justification changed, or an advisory-only unused addition.
 */
export type SuppressionOrigin = "new" | "changed" | "unused";

/**
 * A category of inline suppression annotation. Each category maps to a distinct
 * icon-led title and a short, plain-text body. Add a new entry here (plus a branch
 * in {@link classifySuppression}) to support future categories such as
 * `required-fix`, `auto-generated`, or `policy-violation`.
 */
export type SuppressionAnnotationCategoryId =
  | "unused-suppression"
  | "missing-justification"
  | "new-suppression"
  | "changed-justification";

interface SuppressionAnnotationCategory {
  /** GitHub Actions workflow-command annotation level. */
  level: "warning" | "error";
  /** Emoji rendered directly in the annotation title so the type is scannable. */
  icon: string;
  /** Short, recognizable title (icon is prepended when formatting). */
  title: string;
  /** Concise, actionable body sentence(s). */
  body: string;
}

const SUPPRESSION_ANNOTATION_CATEGORIES: Record<
  SuppressionAnnotationCategoryId,
  SuppressionAnnotationCategory
> = {
  "unused-suppression": {
    level: "warning",
    icon: "⚠️",
    title: "New Unused Suppression",
    body:
      "No diagnostic matched this new suppression during no-emit compilation. Check whether it " +
      "can be removed; disabled rules, unavailable libraries, and skipped emitters can also leave it unmatched.",
  },
  "missing-justification": {
    level: "error",
    icon: "❌",
    title: "Missing Justification",
    body:
      "Authors must justify this suppression before review can proceed. Please add a separate " +
      'justification string after the rule id. (for example #suppress "<rule-id>" "<valid ' +
      'justification>" ). Review stays pending until a justification is added.',
  },
  "new-suppression": {
    level: "warning",
    icon: "⚠️",
    title: "New Suppression",
    body:
      "Authors should avoid adding new suppressions and prefer fixing the underlying issue; " +
      "reviewers should approve only when there is a clear, compelling justification and no reasonable alternative.",
  },
  "changed-justification": {
    level: "warning",
    icon: "⚠️",
    title: "Changed Justification",
    body:
      "The justification for an existing suppression changed and needs review to confirm the updated " +
      "rationale is still appropriate or if the suppression should be addressed.",
  },
};

/**
 * Checked suppressions require justification; advisory-only unused additions remain warnings.
 */
export function classifySuppression(
  suppression: SuppressionRecord,
  origin: SuppressionOrigin,
): SuppressionAnnotationCategoryId {
  if (origin === "unused") {
    return "unused-suppression";
  }
  if (!suppression.justification?.trim()) {
    return "missing-justification";
  }

  return origin === "changed" ? "changed-justification" : "new-suppression";
}

/**
 * Escapes a value for use in the message portion of a GitHub Actions workflow command.
 * See: https://docs.github.com/actions/using-workflows/workflow-commands-for-github-actions
 */
function escapeAnnotationMessage(value: string): string {
  return value.replaceAll("%", "%25").replaceAll("\r", "%0D").replaceAll("\n", "%0A");
}

/**
 * Escapes a value for use in a property (e.g. `file`, `title`) of a GitHub Actions workflow
 * command. Properties additionally escape `,` and `:`.
 */
function escapeAnnotationProperty(value: string): string {
  return escapeAnnotationMessage(value).replaceAll(",", "%2C").replaceAll(":", "%3A");
}

/**
 * Formats a single GitHub Actions annotation for a suppression, anchored to its source
 * file and location so it renders inline on the pull request diff. The annotation level
 * (`::warning` vs `::error`) and icon-led title depend on the suppression's
 * {@link classifySuppression category}.
 */
export function formatSuppressionAnnotation(
  suppression: SuppressionRecord,
  origin: SuppressionOrigin,
  unused = false,
): string {
  const classification = classifySuppression(suppression, origin);
  const category =
    SUPPRESSION_ANNOTATION_CATEGORIES[
      unused && classification !== "missing-justification" ? "unused-suppression" : classification
    ];
  const title = `${category.icon} ${category.title}`;
  const properties = [
    `file=${escapeAnnotationProperty(suppression.sourceFile)}`,
    `line=${suppression.location.line}`,
    `col=${suppression.location.column}`,
    `title=${escapeAnnotationProperty(title)}`,
  ].join(",");
  return `::${category.level} ${properties}::${escapeAnnotationMessage(category.body)}`;
}

/**
 * Emits GitHub Actions annotations (via {@link console.log}) for the reported new and
 * changed suppressions, so they surface as inline comments on the pull request diff. New
 * suppressions are classified with origin `"new"`; changed suppressions are anchored to
 * their head-side (`after`) location and classified with origin `"changed"`.
 * Unused additions outside that subset are advisory warnings.
 */
export function emitSuppressionAnnotations(reported: {
  newSuppressions: SuppressionRecord[];
  changedSuppressions: SuppressionChange[];
  unusedSuppressions?: SuppressionRecord[];
}): void {
  const key = (record: SuppressionRecord) =>
    JSON.stringify([
      record.specPath,
      record.sourceFile,
      record.location.line,
      record.location.column,
      record.ruleName,
    ]);
  const unused = new Set((reported.unusedSuppressions ?? []).map(key));
  const reportedNew = new Set(reported.newSuppressions.map(key));
  const records: { record: SuppressionRecord; origin: SuppressionOrigin }[] = [
    ...reported.newSuppressions.map((record) => ({ record, origin: "new" as const })),
    ...(reported.unusedSuppressions ?? [])
      .filter((record) => !reportedNew.has(key(record)))
      .map((record) => ({ record, origin: "unused" as const })),
    ...reported.changedSuppressions.map((change) => ({
      record: change.after,
      origin: "changed" as const,
    })),
  ];

  for (const { record, origin } of records) {
    console.log(formatSuppressionAnnotation(record, origin, unused.has(key(record))));
  }
}
