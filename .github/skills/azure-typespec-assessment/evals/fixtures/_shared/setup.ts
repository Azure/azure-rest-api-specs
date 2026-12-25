import { execFileSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const fixtureRoot = path.dirname(fileURLToPath(import.meta.url));
const projectPath = "specification/widget/resource-manager/Microsoft.Widget/Widget";

function parseArgs(argv: string[]) {
  const parsed: Record<string, string> = {};
  for (let i = 0; i < argv.length; i++) {
    const token = argv[i];
    if (!token.startsWith("--")) continue;
    const key = token.slice(2);
    const next = argv[i + 1];
    if (!next || next.startsWith("--")) {
      parsed[key] = "true";
    } else {
      parsed[key] = next;
      i++;
    }
  }
  return parsed;
}

const args = parseArgs(process.argv.slice(2));
const baselineMessage = args["baseline-message"] || "Widget fixture baseline";
const headMessage = args["head-message"] || "Widget fixture head update";
const label = args.label || "Widget fixture";

if (path.resolve(fixtureRoot) !== path.resolve(process.cwd(), "eval-fixture")) {
  throw new Error("Run setup from the eval workspace with its staged eval-fixture directory.");
}

for (const name of [".git", ".gitignore", "package.json", "pnpm-lock.yaml", "pnpm-workspace.yaml", projectPath]) {
  if (fs.existsSync(path.join(process.cwd(), name))) {
    throw new Error(`Refusing to overwrite existing ${name}; run setup in a fresh eval workspace.`);
  }
}

function filesUnder(directory: string) {
  const files: [string, Buffer][] = [];
  const visit = (current: string, relative = "") => {
    for (const entry of fs.readdirSync(current, { withFileTypes: true }).sort((a, b) =>
      a.name.localeCompare(b.name),
    )) {
      const childRelative = path.join(relative, entry.name);
      const child = path.join(current, entry.name);
      if (entry.isDirectory()) {
        visit(child, childRelative);
      } else {
        files.push([childRelative, fs.readFileSync(child)]);
      }
    }
  };
  visit(directory);
  return files;
}

function git(commandArgs: string[], env: NodeJS.ProcessEnv = process.env) {
  const gitEnv = { ...env };
  delete gitEnv.GIT_DIR;
  delete gitEnv.GIT_WORK_TREE;
  return execFileSync("git", commandArgs, {
    cwd: process.cwd(),
    encoding: "utf8",
    stdio: ["ignore", "pipe", "pipe"],
    env: gitEnv,
  }).trim();
}

function writeSnapshot(files: [string, Buffer][], root = projectPath) {
  for (const [relative, content] of files) {
    const destination = path.join(process.cwd(), root, relative);
    fs.mkdirSync(path.dirname(destination), { recursive: true });
    fs.writeFileSync(destination, content);
  }
}

const workspaceInputsPath = path.join(fixtureRoot, "workspace-inputs");
const workspaceInputs: [string, Buffer][] = fs.existsSync(workspaceInputsPath)
  ? filesUnder(workspaceInputsPath)
  : ["package.json", "pnpm-lock.yaml", "pnpm-workspace.yaml"].map((name) => [
      name,
      fs.readFileSync(path.join(fixtureRoot, name)),
    ]);
for (const required of ["package.json", "pnpm-lock.yaml", "pnpm-workspace.yaml"]) {
  if (!workspaceInputs.some(([name]) => name === required)) {
    throw new Error(`Assessment workspace dependency inputs are missing ${required}.`);
  }
}
for (const [relative] of workspaceInputs) {
  if (fs.existsSync(path.join(process.cwd(), relative))) {
    throw new Error(`Refusing to overwrite existing ${relative}; run setup in a fresh eval workspace.`);
  }
}
const baseline = filesUnder(path.join(fixtureRoot, "base"));
const target = filesUnder(path.join(fixtureRoot, "head"));

fs.copyFileSync(path.join(fixtureRoot, ".gitignore"), path.join(process.cwd(), ".gitignore"));
writeSnapshot(workspaceInputs, ".");
writeSnapshot(baseline);
fs.rmSync(path.join(fixtureRoot, "base"), { recursive: true, force: true });
fs.rmSync(path.join(fixtureRoot, "head"), { recursive: true, force: true });

git(["init", "--quiet", "-b", "main"]);
git(["config", "user.name", "Assessment Eval"]);
git(["config", "user.email", "assessment-eval@example.invalid"]);
git(["config", "core.autocrlf", "false"]);
git(["config", "commit.gpgsign", "false"]);
git(["add", "--", ".gitignore", projectPath]);
// Keep the Windows command line short without staging unrelated workspace files.
for (let i = 0; i < workspaceInputs.length; i += 20) {
  git(["add", "--force", "--", ...workspaceInputs.slice(i, i + 20).map(([file]) => file)]);
}

const baselineEnv = {
  ...process.env,
  GIT_AUTHOR_DATE: "2025-01-01T00:00:00Z",
  GIT_COMMITTER_DATE: "2025-01-01T00:00:00Z",
};
git(["commit", "--quiet", "-m", baselineMessage], baselineEnv);
const baselineCommit = git(["rev-parse", "HEAD"]);
git(["update-ref", "refs/remotes/origin/main", baselineCommit]);
git(["switch", "--quiet", "-c", "fixture-head"]);

writeSnapshot(target);
git(["add", "--", projectPath]);
const targetEnv = {
  ...process.env,
  GIT_AUTHOR_DATE: "2025-01-02T00:00:00Z",
  GIT_COMMITTER_DATE: "2025-01-02T00:00:00Z",
};
git(["commit", "--quiet", "-m", headMessage], targetEnv);

console.log(`Prepared ${label}: base=${baselineCommit} head=${git(["rev-parse", "HEAD"])}`);
