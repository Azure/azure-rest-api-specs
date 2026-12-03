import {
  compile,
  createSourceFile,
  formatDiagnostic,
  NodeHost,
  resolveCompilerOptions,
  type CompilerHost,
} from "@typespec/compiler";
import { getSuppressions } from "@typespec/compiler/ast";
import path from "node:path";
import { simpleGit } from "simple-git";
import { normalizeRepoPath } from "./path-utils.ts";
import type { SuppressionRecord } from "./types.ts";

/** Overlay tracked revision files without checking out or modifying the user's working tree. */
export function createRevisionHost(repoRoot: string, revision: string): CompilerHost {
  const git = simpleGit(repoRoot);
  const directories = new Map<string, Promise<Map<string, boolean>>>();
  function readDirectory(directory: string): Promise<Map<string, boolean>> {
    let entries = directories.get(directory);
    if (!entries) {
      entries = (async () => {
        if (
          directory !== "." &&
          !(await readDirectory(path.posix.dirname(directory))).get(path.posix.basename(directory))
        ) {
          return missing(directory);
        }
        const output = await git.raw([
          "ls-tree",
          "-z",
          directory === "." ? revision : `${revision}:${directory}`,
        ]);
        return new Map(
          output
            .split("\0")
            .filter(Boolean)
            .map((entry): [string, boolean] => [
              entry.slice(entry.indexOf("\t") + 1),
              entry.startsWith("040000 "),
            ]),
        );
      })();
      directories.set(directory, entries);
    }
    return entries;
  }
  const contents = new Map<string, Promise<string>>();
  function revisionPath(file: string): string | undefined {
    const relative = normalizeRepoPath(path.relative(repoRoot, file)) || ".";
    return relative === ".." ||
      relative.startsWith("../") ||
      path.isAbsolute(relative) ||
      relative.split("/").includes("node_modules")
      ? undefined
      : relative;
  }
  function missing(file: string): never {
    throw Object.assign(new Error(`File not found in ${revision}: ${file}`), { code: "ENOENT" });
  }
  return {
    ...NodeHost,
    async readFile(file) {
      const relative = revisionPath(file);
      if (relative === undefined) return NodeHost.readFile(file);
      if (
        (await readDirectory(path.posix.dirname(relative))).get(path.posix.basename(relative)) !==
        false
      ) {
        return missing(file);
      }
      let content = contents.get(relative);
      if (!content) {
        content = git.show([`${revision}:${relative}`]);
        contents.set(relative, content);
      }
      return createSourceFile(await content, file);
    },
    async stat(file) {
      const relative = revisionPath(file);
      if (relative === undefined) return NodeHost.stat(file);
      const directory =
        relative === "."
          ? true
          : (await readDirectory(path.posix.dirname(relative))).get(path.posix.basename(relative));
      if (directory === undefined) return missing(file);
      return {
        isFile: () => !directory,
        isDirectory: () => directory,
      };
    },
    async readDir(file) {
      const relative = revisionPath(file);
      if (relative === undefined) return NodeHost.readDir(file);
      return [...(await readDirectory(relative)).keys()];
    },
    async realpath(file) {
      if (revisionPath(file) === undefined) return NodeHost.realpath(file);
      return file;
    },
  };
}

function locationKey(file: string, line: number, column: number): string {
  return `${normalizeRepoPath(file)}:${line}:${column}`;
}

export async function findNewUnusedSuppressions(
  repoRoot: string,
  newSuppressions: SuppressionRecord[],
  host: CompilerHost = NodeHost,
): Promise<SuppressionRecord[]> {
  const unused: SuppressionRecord[] = [];
  const bySpec = Map.groupBy(
    newSuppressions.filter((record) => record.sourceKind === "inline"),
    (record) => record.specPath,
  );
  for (const [specPath, candidates] of bySpec) {
    try {
      const folder = path.resolve(repoRoot, specPath);
      const files = await host.readDir(folder);
      const entrypoint =
        !files.includes("main.tsp") && files.includes("client.tsp")
          ? path.join(folder, "client.tsp")
          : folder;
      const [options, diagnostics] = await resolveCompilerOptions(host, {
        cwd: repoRoot,
        entrypoint,
        env: process.env,
        overrides: { warnAsError: false },
      });
      const program = diagnostics.some((diagnostic) => diagnostic.severity === "error")
        ? undefined
        : await compile(host, entrypoint, { ...options, emit: [] });
      const errors = [...diagnostics, ...(program?.diagnostics ?? [])].filter(
        (diagnostic) => diagnostic.severity === "error",
      );
      if (!program || errors.length > 0) {
        console.warn(
          `Unable to determine unused suppressions for ${specPath}:\n` +
            errors.map((diagnostic) => formatDiagnostic(diagnostic)).join("\n"),
        );
        continue;
      }

      const unmatched = new Set(
        getSuppressions(program)
          .filter((suppression) => !suppression.used)
          .map(({ location }) => {
            const { line, character } = location.file.getLineAndCharacterOfPosition(location.pos);
            return locationKey(
              path.relative(repoRoot, location.file.path),
              line + 1,
              character + 1,
            );
          }),
      );
      unused.push(
        ...candidates.filter(
          (record) =>
            !(options.emit ?? []).some((emitter) =>
              [emitter, emitter.replace(/^@[^/]+\//, "")].some((name) =>
                record.ruleName.startsWith(`${name}/`),
              ),
            ) &&
            unmatched.has(
              locationKey(record.sourceFile, record.location.line, record.location.column),
            ),
        ),
      );
    } catch (error) {
      console.warn(`Unable to determine unused suppressions for ${specPath}:\n${String(error)}`);
    }
  }
  return unused;
}
