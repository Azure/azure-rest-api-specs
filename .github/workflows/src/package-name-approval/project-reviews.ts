import { z } from "zod";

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

export type ProjectNamespaceResult = z.infer<typeof ProjectNamespaceResultSchema>;
export type ReviewRow = { namespace: string | null; status: string };
export type ProjectReviewTable = Map<string, ReviewRow>;

export function projectReviewMarker(path: string): string {
  return `<!-- package-name-project:${encodeURIComponent(path)} -->`;
}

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
