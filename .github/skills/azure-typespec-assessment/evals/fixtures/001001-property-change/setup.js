const { execFileSync } = require("node:child_process");
const fs = require("node:fs");
const path = require("node:path");

const fixtureRoot = __dirname;
const projectPath = "specification/widget/resource-manager/Microsoft.Widget/Widget";

function parseArgs(argv) {
  const parsed = {};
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

function filesUnder(directory) {
  const files = [];
  const visit = (current, relative = "") => {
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

function git(commandArgs, env = process.env) {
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

function writeSnapshot(files) {
  for (const [relative, content] of files) {
    const destination = path.join(process.cwd(), projectPath, relative);
    fs.mkdirSync(path.dirname(destination), { recursive: true });
    fs.writeFileSync(destination, content);
  }
}

const rootFiles = [
  ".gitignore",
  "package.json",
  "pnpm-lock.yaml",
  "pnpm-workspace.yaml",
].map((name) => [name, fs.readFileSync(path.join(fixtureRoot, name))]);
const baseline = filesUnder(path.join(fixtureRoot, "base"));
const target = filesUnder(path.join(fixtureRoot, "head"));

for (const [relative, content] of rootFiles) {
  fs.writeFileSync(path.join(process.cwd(), relative), content);
}
writeSnapshot(baseline);
fs.rmSync(path.join(fixtureRoot, "base"), { recursive: true, force: true });
fs.rmSync(path.join(fixtureRoot, "head"), { recursive: true, force: true });

git(["init", "--quiet", "-b", "main"]);
git(["config", "user.name", "Assessment Eval"]);
git(["config", "user.email", "assessment-eval@example.invalid"]);
git(["config", "core.autocrlf", "false"]);
git(["config", "commit.gpgsign", "false"]);
git([
  "add",
  "--",
  ".gitignore",
  "package.json",
  "pnpm-lock.yaml",
  "pnpm-workspace.yaml",
  projectPath,
]);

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
