import { z } from "zod";
import { parseExistingComments, type IssueComment } from "@azure-tools/github-core/comment";

export const REVIEW_COMMENT_AUTHOR = "github-actions[bot]";
export const ANALYSIS_REQUIRED_MARKER = "<!-- package-name-analysis-required -->";

/** Only the workflow's latest review comment can carry persisted review state. */
export function getReviewComment(comments: IssueComment[]) {
  const [id, body] = parseExistingComments(
    comments.filter((comment) => comment.user?.login === REVIEW_COMMENT_AUTHOR),
    "package-name-review-bot",
  );
  return { id, body };
}

// Artifact text is rendered into Markdown and later read back as approval evidence.
// Reject characters that could create extra table rows or project markers.
const ReviewTextSchema = z
  .string()
  .min(1)
  .regex(/^[^\r\n`|<>]+$/);
const PackageNamesSchema = z.record(z.string().regex(/^\w+$/), ReviewTextSchema);

export const FormatValidationResultSchema = z.object({
  valid: z.boolean(),
  namespace: ReviewTextSchema,
  language: z.string().regex(/^\w+$/),
  matchedRule: z.string().optional(),
  error: z
    .string()
    .regex(/^[^\r\n]*$/)
    .optional(),
});

export const ProjectNamespaceResultSchema = z.object({
  typespecPath: ReviewTextSchema,
  namespacesFound: PackageNamesSchema,
  namespaces: PackageNamesSchema.default({}),
  allConfiguredPackageNames: PackageNamesSchema.default({}),
  allConfiguredNamespaces: PackageNamesSchema.default({}),
  formatResults: z.array(FormatValidationResultSchema).default([]),
  isMgmt: z.boolean(),
  isDataPlane: z.boolean(),
});

// PR-wide approval labels cannot represent different plane policies in one review.
export const PackageNameResultsSchema = z
  .object({
    projects: z.array(ProjectNamespaceResultSchema).min(1),
    prNumber: z.number().int().positive(),
  })
  .superRefine(({ projects }, ctx) => {
    if (
      new Set(projects.map((project) => project.typespecPath)).size !== projects.length ||
      projects.some(
        (project) =>
          project.isMgmt !== projects[0].isMgmt ||
          project.isMgmt === project.isDataPlane ||
          Object.keys(project.namespacesFound).length === 0,
      )
    ) {
      ctx.addIssue({ code: "custom", message: "Invalid or mixed-plane package-name projects" });
    }
  });

export type ProjectNamespaceResult = z.infer<typeof ProjectNamespaceResultSchema>;
/** The namespace field holds the displayed package name; null means not yet configured. */
export type ReviewRow = { namespace: string | null; status: string };
export type ProjectReviewTable = Map<string, ReviewRow>;

/** Keep table identity independent of its heading, position, or proposed package names. */
export function projectReviewMarker(path: string): string {
  return `<!-- package-name-project:${encodeURIComponent(path)} -->`;
}

/**
 * Read the six-column review tables by project marker, rejecting duplicate identities.
 * Unmarked rows cannot establish which project was approved, so they are not reused.
 * The caller must verify that the comment belongs to the workflow bot.
 */
export function parseProjectReviewTables(body: string): Map<string, ProjectReviewTable> {
  const projects = new Map<string, ProjectReviewTable>();
  let table: ProjectReviewTable | undefined;
  for (const line of body.split("\n")) {
    const marker = /^<!-- package-name-project:(.+) -->$/.exec(line);
    if (marker) {
      const path = decodeURIComponent(marker[1]);
      if (projects.has(path)) throw new Error(`Duplicate package-name review project: ${path}`);
      table = new Map();
      projects.set(path, table);
      continue;
    }
    if (!table || !line.startsWith("|")) continue;
    const cells = line.split("|").map((cell) => cell.trim());
    if (cells.length !== 8 || !/^\w+$/.test(cells[1]) || cells[1] === "Language") continue;
    if (table.has(cells[1])) {
      throw new Error(`Duplicate package-name review language: ${cells[1]}`);
    }
    table.set(cells[1], {
      namespace: /^`([^`]+)`$/.exec(cells[2])?.[1] ?? null,
      status: cells[5],
    });
  }
  return projects;
}

/**
 * Compute approval preservation and resets for one project without changing GitHub state.
 * The caller must supply previous rows for this exact project path, not matching names.
 */
export function reviewProject(
  project: ProjectNamespaceResult,
  tier1: string[],
  previous?: ProjectReviewTable,
): {
  languages: string[];
  preservedApprovals: ProjectReviewTable;
  pendingLanguages: string[];
  resetLanguages: string[];
} {
  const languages = [...new Set([...tier1, ...Object.keys(project.namespacesFound)])];
  const preservedApprovals: ProjectReviewTable = new Map();
  // Renaming an existing package requires the project's languages to reconfirm alignment.
  // Configuring a previously unnamed language requires only that language's new approval.
  const changedExistingName = languages.some((language) => {
    const prior = previous?.get(language)?.namespace;
    const current =
      project.namespacesFound[language] ?? project.allConfiguredPackageNames[language] ?? null;
    return prior !== undefined && prior !== null && prior !== current;
  });
  for (const language of languages) {
    const prior = previous?.get(language);
    const current =
      project.namespacesFound[language] ?? project.allConfiguredPackageNames[language] ?? null;
    if (
      !changedExistingName &&
      prior?.namespace === current &&
      prior.status.startsWith("✅ Approved")
    ) {
      preservedApprovals.set(language, prior);
    }
  }
  const pendingLanguages = languages.filter((language) => !preservedApprovals.has(language));
  const resetLanguages = pendingLanguages.filter((language) =>
    previous?.get(language)?.status.startsWith("✅ Approved"),
  );
  return { languages, preservedApprovals, pendingLanguages, resetLanguages };
}
