import fs from "node:fs";
import path from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { dependencyInputs } from "../../scripts/dependency-inputs.ts";

const SCRIPT_DIR = path.dirname(fileURLToPath(import.meta.url));
const REPOSITORY_ROOT = path.resolve(SCRIPT_DIR, "../../../../../");
const OUTPUT_DIR = path.resolve(SCRIPT_DIR, "../.generated/workspace-inputs");

export function stageWorkspaceInputs() {
  fs.rmSync(OUTPUT_DIR, { recursive: true, force: true });
  const inputs = dependencyInputs(REPOSITORY_ROOT);
  for (const file of inputs.keys()) {
    if (path.posix.basename(file) === ".npmrc") inputs.delete(file);
  }
  for (const required of ["package.json", "pnpm-lock.yaml", "pnpm-workspace.yaml"]) {
    if (!inputs.has(required)) {
      throw new Error(`Assessment dependency inputs are missing ${required}.`);
    }
  }

  for (const [file, content] of inputs) {
    const destination = path.join(OUTPUT_DIR, ...file.split("/"));
    fs.mkdirSync(path.dirname(destination), { recursive: true });
    fs.writeFileSync(destination, content);
  }
  console.log(
    `Staged ${inputs.size} shared workspace dependency input files; excluded npm configuration.`,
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
