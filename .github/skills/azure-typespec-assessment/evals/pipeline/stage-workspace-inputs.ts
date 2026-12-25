import { execFileSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { dependencyInputs } from "../../scripts/dependency-inputs.ts";

const SCRIPT_DIR = path.dirname(fileURLToPath(import.meta.url));
const REPOSITORY_ROOT = path.resolve(SCRIPT_DIR, "../../../../../");
const OUTPUT_DIR = path.resolve(SCRIPT_DIR, "../.generated/workspace-inputs");

export function stageWorkspaceInputs(repositoryRoot = REPOSITORY_ROOT, outputDir = OUTPUT_DIR) {
  const inputs = dependencyInputs(repositoryRoot);
  const paths = [...inputs.keys()];
  const allowed = new Set<string>();
  for (let i = 0; i < paths.length; i += 50) {
    const listed = execFileSync(
      "git",
      [
        "ls-files",
        "--cached",
        "--others",
        "--exclude-standard",
        "-z",
        "--",
        ...paths.slice(i, i + 50),
      ],
      { cwd: repositoryRoot, encoding: "utf8" },
    );
    for (const file of listed.split("\0")) if (file) allowed.add(file);
  }
  for (const file of inputs.keys()) {
    if (!allowed.has(file) || path.posix.basename(file) === ".npmrc") inputs.delete(file);
  }
  for (const required of ["package.json", "pnpm-lock.yaml", "pnpm-workspace.yaml"]) {
    if (!inputs.has(required)) {
      throw new Error(`Assessment dependency inputs are missing ${required}.`);
    }
  }

  fs.rmSync(outputDir, { recursive: true, force: true });
  for (const [file, content] of inputs) {
    const destination = path.join(outputDir, ...file.split("/"));
    fs.mkdirSync(path.dirname(destination), { recursive: true });
    fs.writeFileSync(destination, content);
  }
  console.log(
    `Staged ${inputs.size} workspace dependency input files; excluded npm configuration.`,
  );
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  try {
    stageWorkspaceInputs();
  } catch (error) {
    console.error(error instanceof Error ? error.message : String(error));
    process.exit(1);
  }
}
