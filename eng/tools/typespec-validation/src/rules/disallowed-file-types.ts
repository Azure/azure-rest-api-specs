import type { ILogger } from "@azure-tools/specs-shared/logger";
import { untilLastSegmentWithParent } from "@azure-tools/specs-shared/path";
import { readdir } from "node:fs/promises";
import { basename, extname, join, resolve } from "pathe";
import { simpleGit } from "simple-git";
import type { Diagnostic, RuleResult } from "../rule-result.ts";
import type { Rule } from "../rule.ts";
import { getSuppressions } from "../utils.ts";

const ALLOWED_EXTENSIONS = new Set([".tsp", ".json", ".yaml", ".yml", ".md"]);
const ALLOWED_FILE_NAMES = new Set([".gitignore", ".gitkeep"]);

function isAllowed(path: string): boolean {
  const name = basename(path);
  return ALLOWED_FILE_NAMES.has(name) || ALLOWED_EXTENSIONS.has(extname(name).toLowerCase());
}

async function removeIgnored(folder: string, paths: string[]): Promise<string[]> {
  if (paths.length === 0) return paths;
  let ignored: string[];
  try {
    ignored = await simpleGit(folder).checkIgnore(paths);
  } catch {
    // Not a Git repository: nothing is ignored.
    return paths;
  }
  const ignoredPaths = new Set(ignored.map((path) => resolve(folder, path)));
  return paths.filter((path) => !ignoredPaths.has(path));
}

export class DisallowedFileTypesRule implements Rule {
  readonly name = "DisallowedFileTypes";
  readonly description = "Reject file types not allowed in the service folder.";

  async execute(folder: string, logger: ILogger): Promise<RuleResult> {
    const serviceFolder = resolve(untilLastSegmentWithParent(folder, "specification") || folder);
    const folders = [serviceFolder];
    const candidates: string[] = [];
    for (const current of folders) {
      for (const entry of await readdir(current, { withFileTypes: true })) {
        const path = join(current, entry.name);
        if (entry.isDirectory()) {
          if (entry.name !== "node_modules" && entry.name !== ".git") folders.push(path);
        } else if (!isAllowed(path)) {
          candidates.push(path);
        }
      }
    }
    const files = await removeIgnored(serviceFolder, candidates);

    const diagnostics: Diagnostic[] = [];
    const reasons = new Set<string>();
    for (const path of files.sort()) {
      const suppression = (await getSuppressions(path)).find(
        (entry) => entry.rules?.includes(this.name) && !entry.subRules?.length,
      );
      if (suppression) {
        logger.debug(`Suppressed ${path}: ${suppression.reason}`);
        reasons.add(suppression.reason);
        continue;
      }
      const extension = extname(basename(path));
      diagnostics.push({
        severity: "error",
        code: "disallowed-file-type",
        message: extension
          ? `Files with the '${extension}' extension are not allowed in service folders.`
          : `Files without an allowed extension are not allowed in service folders.`,
        path,
        help: `Service folders may only contain ${[...ALLOWED_EXTENSIONS].join(", ")}, .gitignore, and .gitkeep files. Remove this file or move tooling, tests, and scripts outside the specification folder.`,
      });
    }

    return {
      success: diagnostics.length === 0,
      diagnostics,
      suppressed:
        diagnostics.length === 0 && reasons.size > 0 ? [...reasons].join("; ") : undefined,
    };
  }
}
