import { compile, formatDiagnostic, NodeHost, resolveCompilerOptions } from "@typespec/compiler";
import { getSuppressions } from "@typespec/compiler/ast";
import path from "node:path";
import { normalizeRepoPath } from "./path-utils.ts";
import type { SuppressionRecord } from "./types.ts";

function locationKey(file: string, line: number, column: number): string {
  return `${normalizeRepoPath(file)}:${line}:${column}`;
}

export async function findUnusedSuppressions(
  repoRoot: string,
  candidates: SuppressionRecord[],
): Promise<SuppressionRecord[]> {
  const unused: SuppressionRecord[] = [];
  const bySpec = Map.groupBy(
    candidates.filter((record) => record.sourceKind === "inline"),
    (record) => record.specPath,
  );
  for (const [specPath, specCandidates] of bySpec) {
    try {
      const folder = path.resolve(repoRoot, specPath);
      const files = await NodeHost.readDir(folder);
      const entrypoint =
        !files.includes("main.tsp") && files.includes("client.tsp")
          ? path.join(folder, "client.tsp")
          : folder;
      const [options, diagnostics] = await resolveCompilerOptions(NodeHost, {
        cwd: repoRoot,
        entrypoint,
        env: process.env,
        overrides: { warnAsError: false },
      });
      const program = diagnostics.some((diagnostic) => diagnostic.severity === "error")
        ? undefined
        : await compile(NodeHost, entrypoint, { ...options, emit: [] });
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
        ...specCandidates.filter((record) =>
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
