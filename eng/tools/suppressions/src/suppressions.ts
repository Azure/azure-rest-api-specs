import { Stats } from "node:fs";
import { access, constants, lstat, readFile } from "node:fs/promises";
import { createRequire } from "node:module";
import { dirname, join, resolve, sep } from "node:path";
import { matchesGlob as matchesGlobPosix, sep as posixSep } from "node:path/posix";
import process from "node:process";
import vm from "node:vm";
import { isSeq, LineCounter, parse as yamlParse, parseDocument } from "yaml";
import * as z from "zod";

export interface Suppression {
  tool: string;
  // String of JavaScript CJS code, executed in a prepared context, that determines if a suppression should be included
  if?: string;
  // Output only exposes "paths".  For input, if "path" is defined, it is inserted at the start of "paths".
  paths: string[];
  rules?: string[];
  subRules?: string[];
  reason: string;
  /** Present when includeSource is enabled. The path is absolute and positions are one-based. */
  source?: { path: string; line: number; column: number };
}

export interface SuppressionOptions {
  /** Include the YAML entry's source location. */
  includeSource?: boolean;
}

export function isWholeToolSuppression(
  suppression: Pick<Suppression, "rules" | "subRules">,
): boolean {
  return !suppression.rules?.length && !suppression.subRules?.length;
}

const suppressionSchema = z.array(
  z
    .object({
      tool: z.string(),
      if: z.string().optional(),
      // For now, input allows "path" alongside "paths".  Lather, may deprecate "path".
      path: z.string().optional(),
      paths: z.array(z.string()).optional(),
      rules: z.array(z.string()).optional(),
      "sub-rules": z.array(z.string()).optional(),
      reason: z.string(),
    })
    .refine((data) => data.path || data.paths?.[0], {
      message: "Either 'path' or 'paths' must be present",
      path: ["path", "paths"],
    })
    .transform((s) => {
      const paths: string[] = Array.from(s.paths || []);
      if (s.path) {
        // if "path" is defined, it is inserted at the start of "paths".
        paths.unshift(s.path);
      }
      return {
        tool: s.tool,
        if: s.if,
        paths: paths,
        rules: s.rules,
        subRules: s["sub-rules"],
        reason: s.reason,
      };
    }),
);

/**
 * Returns the suppressions for a tool applicable to a path.  Walks up the directory tree to find all files named
 * "suppressions.yaml", parses and validates the contents, and returns the suppressions matching the tool and path.
 * Suppressions are ordered by file (closest to path is first), then within the file (closest to top is first).
 *
 * @param tool Name of tool. Matched against property "tool" in suppressions.yaml.
 * @param path Path to file or directory under analysis.
 * @param context Values made available to conditional suppressions.
 * @param options Options for the returned suppressions.
 * @returns Array of suppressions matching tool and path (may be empty).
 *
 * @example
 * ```
 * // Prints
 * // '[{
 * //   "tool":"TypeSpecRequirement",
 * //   "paths":["data-plane/foo/stable/2024-01-01/*.json"],
 * //   "reason":"foo"
 * //  }]':
 * console.log(JSON.stringify(getSuppressions(
 *   "TypeSpecRequirement",
 *   "specification/foo/data-plane/Foo/stable/2024-01-01/foo.json"))
 * );
 * ```
 */
export async function getSuppressions(
  tool: string,
  path: string,
  context: Record<string, unknown> = {},
  options: SuppressionOptions = {},
): Promise<Suppression[]> {
  path = resolve(path);

  // If path doesn't exist, throw instead of returning "[]" to prevent confusion
  await access(path, constants.R_OK);

  const suppressionsFiles: string[] = await findSuppressionsFiles(path);
  let suppressions: Suppression[] = [];

  for (const suppressionsFile of suppressionsFiles) {
    suppressions = suppressions.concat(
      getSuppressionsFromYaml(
        tool,
        path,
        suppressionsFile,
        await readFile(suppressionsFile, { encoding: "utf8" }),
        context,
        options,
      ),
    );
  }

  return suppressions;
}

/**
 * Returns the suppressions for any of the specified tools applicable to a path.
 *
 * Tool names are evaluated in the order provided. Duplicate names are ignored.
 *
 * @param tools Names of tools. Matched against property "tool" in suppressions.yaml.
 * @param path Path to file or directory under analysis.
 * @param context Values made available to conditional suppressions.
 * @param options Options for the returned suppressions.
 * @returns Array of suppressions matching any tool and path (may be empty).
 */
export async function getSuppressionsForTools(
  tools: readonly string[],
  path: string,
  context: Record<string, unknown> = {},
  options: SuppressionOptions = {},
): Promise<Suppression[]> {
  return (
    await Promise.all(
      [...new Set(tools)].map(async (tool) => await getSuppressions(tool, path, context, options)),
    )
  ).flat();
}

/**
 * Returns the suppressions for a tool applicable to a path, given the path and content of the suppressions.yaml.
 * Extracted for unit testing.
 *
 * @internal
 *
 * @param tool Name of tool. Matched against property "tool" in suppressions.yaml.
 * @param path Path to file under analysis.
 * @param suppressionsFile Path to suppressions.yaml file.
 * @param suppressionsYaml Content of suppressions.yaml file.
 * @param context Values made available to conditional suppressions.
 * @param options Options for the returned suppressions.
 * @returns Array of suppressions matching tool and path (may be empty).
 * @example
 * ```
 * // Prints
 * // '[{
 * //    "tool":"TypeSpecRequirement",
 * //    "path":"data-plane/foo/stable/2024-01-01/*.json",
 * //    "reason":"foo"
 * // }]':
 * console.log(JSON.stringify(_getSuppressionsFromYaml(
 *  "TypeSpecRequirement",
 *  "specification/foo/data-plane/Foo/stable/2024-01-01/foo.json",
 *  "specification/foo/suppressions.yaml",
 *  '- tool: TypeSpecRequirement\n paths: ["data-plane/foo/stable/2024-01-01/*.json"]\n reason: foo'
 * )));
 * ```
 */
export function getSuppressionsFromYaml(
  tool: string,
  path: string,
  suppressionsFile: string,
  suppressionsYaml: string,
  context: Record<string, unknown> = {},
  options: SuppressionOptions = {},
): Suppression[] {
  path = resolve(path);
  suppressionsFile = resolve(suppressionsFile);

  const lineCounter = options.includeSource ? new LineCounter() : undefined;
  const document = lineCounter ? parseDocument(suppressionsYaml, { lineCounter }) : undefined;
  if (document) {
    // parseDocument collects warnings instead of emitting them as yamlParse does.
    for (const warning of document.warnings) {
      process.emitWarning(warning);
    }
    if (document.errors.length > 0) {
      throw document.errors[0];
    }
  }

  // Treat empty yaml as empty array
  const parsedYaml: unknown = (document ? document.toJS() : yamlParse(suppressionsYaml)) ?? [];

  let suppressions: Suppression[];
  try {
    // Throws if parsedYaml doesn't match schema
    suppressions = suppressionSchema.parse(parsedYaml);
  } catch (err) {
    let finalErr = err;
    if (err instanceof z.ZodError) {
      finalErr = new Error(z.prettifyError(err), { cause: err });
    }
    throw finalErr;
  }

  if (document && lineCounter && suppressions.length > 0) {
    if (!isSeq(document.contents)) {
      throw new Error(`Cannot locate suppression entries in ${suppressionsFile}`);
    }
    const entries = document.contents.items;
    suppressions.forEach((suppression, index) => {
      const offset = entries[index]?.range?.[0];
      if (offset === undefined) {
        throw new Error(`Cannot locate suppression entry ${index + 1} in ${suppressionsFile}`);
      }
      const { line, col } = lineCounter.linePos(offset);
      suppression.source = { path: suppressionsFile, line, column: col };
    });
  }

  // Make "require" available inside sandbox for CJS imports
  const sandbox = { ...context, require: createRequire(import.meta.url) };

  return (
    suppressions
      // Tool name
      .filter((s) => s.tool === tool)
      // Path
      .filter((s) => {
        // Minimatch only allows forward-slashes in patterns and input
        const pathPosix: string = path.split(sep).join(posixSep);

        return s.paths.some((suppressionPath) => {
          const pattern: string = join(dirname(suppressionsFile), suppressionPath)
            .split(sep)
            .join(posixSep);
          return matchesGlobPosix(pathPosix, pattern);
        });
      })
      // If
      .filter((s) => s.if === undefined || vm.runInNewContext(s.if, sandbox))
  );
}

/**
 * Returns absolute paths to all suppressions.yaml files applying to input (or "undefined" if none found).
 * Walks up directory tree, returning all files matching "suppressions.yaml", in order (may be empty);
 *
 * @param path Path to file under analysis.
 *
 * @example
 * ```
 * // Prints
 * //   '/home/user/specs/specification/foo/suppressions.yaml'
 * //   '/home/user/specs/specification/suppressions.yaml
 * console.log(findSuppressionsYaml(
 *   "specification/foo/data-plane/Foo/stable/2024-01-01/foo.json"
 * ));
 * ```
 */
async function findSuppressionsFiles(path: string): Promise<string[]> {
  const suppressionsFiles: string[] = [];

  path = resolve(path);

  const stats: Stats = await lstat(path);
  let currentDirectory: string = stats.isDirectory() ? path : dirname(path);

  while (true) {
    const suppressionsFile: string = join(currentDirectory, "suppressions.yaml");
    try {
      // Throws if file cannot be read
      await access(suppressionsFile, constants.R_OK);
      suppressionsFiles.push(suppressionsFile);
    } catch {
      // File does not exist (or cannot be read), so skip this directory and check the parent
    }

    const parentDirectory: string = dirname(currentDirectory);
    if (parentDirectory !== currentDirectory) {
      currentDirectory = parentDirectory;
    } else {
      // Reached fs root
      break;
    }
  }

  return suppressionsFiles;
}
