import { execFileSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";

const DEFAULT_SPEC_PATH = "specification/widget/resource-manager/Microsoft.Widget/Widget";
const CONFIG_FILES = [
  "package.json",
  "pnpm-lock.yaml",
  "pnpm-workspace.yaml",
  ".npmrc",
  ".pnpmfile.cjs",
  "pnpmfile.cjs",
  ".pnpmfile.mjs",
  "pnpmfile.mjs",
];
const DEPENDENCY_SECTIONS = [
  "dependencies",
  "devDependencies",
  "optionalDependencies",
  "peerDependencies",
] as const;

function parseArgs(values: string[]) {
  const result: Record<string, string> = {};
  for (let index = 0; index < values.length; index += 2) {
    const option = values[index];
    const value = values[index + 1];
    if (!option?.startsWith("--") || value === undefined || value.startsWith("--")) {
      throw new Error(`Expected --name value arguments, got '${values.join(" ")}'.`);
    }
    result[option.slice(2).replaceAll("-", "_")] = value;
  }
  return result;
}

function moduleDirectory() {
  const pathname = decodeURIComponent(new URL(import.meta.url).pathname).replace(
    /^\/([A-Za-z]:)/,
    "$1",
  );
  return path.dirname(path.normalize(pathname));
}

function findWorkspaceRoot(start: string): string {
  let current = path.resolve(start);
  while (true) {
    if (
      fs.existsSync(path.join(current, "package.json")) &&
      fs.existsSync(path.join(current, "pnpm-workspace.yaml")) &&
      fs.existsSync(path.join(current, "pnpm-lock.yaml"))
    ) {
      return current;
    }
    const parent = path.dirname(current);
    if (parent === current) {
      throw new Error(`Unable to find the workspace root above ${start}.`);
    }
    current = parent;
  }
}

function defaultWorkspaceSource() {
  const seed = path.resolve(process.cwd(), "workspace-seed");
  return fs.existsSync(seed) && fs.statSync(seed).isDirectory()
    ? findWorkspaceRoot(seed)
    : findWorkspaceRoot(moduleDirectory());
}

function git(repo: string, args: string[]): string {
  return execFileSync("git", ["--no-pager", ...args], {
    cwd: repo,
    encoding: "utf8",
    windowsHide: true,
  }).trim();
}

function copyTree(source: string, target: string) {
  if (!fs.existsSync(source) || !fs.statSync(source).isDirectory()) {
    throw new Error(`Fixture directory does not exist: ${source}`);
  }
  fs.mkdirSync(path.dirname(target), { recursive: true });
  fs.cpSync(source, target, { recursive: true, force: true });
}

function assertEmptyOrMissing(directory: string) {
  if (fs.existsSync(directory) && fs.readdirSync(directory, { withFileTypes: true }).length > 0) {
    throw new Error(`--repo-out must be missing or empty: ${directory}`);
  }
}

function readJson(file: string): Record<string, unknown> {
  const value: unknown = JSON.parse(fs.readFileSync(file, "utf8"));
  if (!value || typeof value !== "object" || Array.isArray(value)) {
    throw new Error(`Expected a JSON object in ${file}.`);
  }
  return value as Record<string, unknown>;
}

function relativePath(root: string, value: string): string {
  const relative = path.relative(root, path.resolve(root, value));
  if (
    !relative ||
    relative === ".." ||
    relative.startsWith(`..${path.sep}`) ||
    path.isAbsolute(relative)
  ) {
    throw new Error(`Dependency input escapes its repository or refers to its root: ${value}`);
  }
  return relative.split(path.sep).join("/");
}

function unquoteYamlScalar(value: string) {
  const withoutComment = value.replace(/\s+#.*$/, "").trim();
  if (withoutComment.startsWith('"') && withoutComment.endsWith('"')) {
    return JSON.parse(withoutComment) as string;
  }
  if (withoutComment.startsWith("'") && withoutComment.endsWith("'")) {
    return withoutComment.slice(1, -1).replaceAll("''", "'");
  }
  return withoutComment;
}

function workspacePatterns(file: string): string[] {
  const lines = fs.readFileSync(file, "utf8").split(/\r?\n/);
  const start = lines.findIndex((line) => /^packages:\s*(?:#.*)?$/.test(line));
  if (start < 0) throw new Error(`Expected packages in ${file}.`);
  const patterns: string[] = [];
  for (const line of lines.slice(start + 1)) {
    if (/^[^\s#]/.test(line)) break;
    const match = /^\s+-\s+(.+?)\s*$/.exec(line);
    if (match) patterns.push(unquoteYamlScalar(match[1]));
  }
  if (!patterns.length) throw new Error(`Expected workspace package patterns in ${file}.`);
  return patterns;
}

function workspaceTargetName(name: string, specifier: string): string {
  const value = specifier.slice("workspace:".length);
  const alias = /^(@[^/]+\/[^@]+|[^@]+)@(?:\*|\^|~|[<>=]|\d)/.exec(value);
  return alias?.[1] ?? name;
}

function dependencyInputs(root: string): Map<string, Buffer> {
  const files = new Map<string, Buffer>();
  const add = (file: string) => {
    const full = path.join(root, file);
    if (fs.existsSync(full) && fs.statSync(full).isFile()) {
      files.set(file.split(path.sep).join("/"), fs.readFileSync(full));
    }
  };
  const addPatches = (patches: unknown) => {
    if (!patches || typeof patches !== "object" || Array.isArray(patches)) return;
    for (const patch of Object.values(patches)) {
      if (typeof patch !== "string") throw new Error("Unsupported pnpm patch path.");
      const file = relativePath(root, patch);
      add(file);
      if (!files.has(file)) throw new Error(`Missing pnpm patch: ${file}`);
    }
  };

  for (const file of CONFIG_FILES) add(file);
  const manifest = readJson(path.join(root, "package.json"));
  const pnpm = manifest.pnpm;
  if (pnpm && typeof pnpm === "object" && !Array.isArray(pnpm)) {
    addPatches((pnpm as Record<string, unknown>).patchedDependencies);
  }

  const workspaceFile = path.join(root, "pnpm-workspace.yaml");
  if (fs.existsSync(workspaceFile)) {
    const patterns = workspacePatterns(workspaceFile);
    const includes = patterns.filter((pattern) => !pattern.startsWith("!"));
    const excludes = patterns
      .filter((pattern) => pattern.startsWith("!"))
      .map((pattern) => `${pattern.slice(1)}/package.json`);
    for (const manifestPath of fs.globSync(
      includes.map((pattern) => `${pattern}/package.json`),
      { cwd: root, exclude: ["**/node_modules/**", "**/.git/**", ...excludes] },
    )) {
      add(relativePath(root, manifestPath));
    }
  }

  const visited = new Set<string>();
  const visitManifest = (file: string) => {
    const value = readJson(path.join(root, file));
    for (const section of DEPENDENCY_SECTIONS) {
      const dependencies = value[section];
      if (!dependencies || typeof dependencies !== "object" || Array.isArray(dependencies))
        continue;
      for (const [name, specifier] of Object.entries(dependencies)) {
        if (typeof specifier !== "string") continue;
        if (specifier.startsWith("file:") || specifier.startsWith("link:")) {
          visitPackage(
            path.resolve(root, path.dirname(file), specifier.slice(specifier.indexOf(":") + 1)),
          );
        } else if (specifier.startsWith("workspace:")) {
          const targetName = workspaceTargetName(name, specifier);
          const candidates = [...files.keys()].filter((entry) => entry.endsWith("/package.json"));
          const dependency = candidates.find((candidate) => {
            const candidateValue: unknown = JSON.parse(files.get(candidate)!.toString("utf8"));
            return (
              candidateValue !== null &&
              typeof candidateValue === "object" &&
              !Array.isArray(candidateValue) &&
              (candidateValue as Record<string, unknown>).name === targetName
            );
          });
          if (!dependency) {
            throw new Error(
              `Workspace dependency ${name} (${targetName}) is unavailable in ${root}.`,
            );
          }
          visitPackage(path.dirname(path.join(root, dependency)));
        }
      }
    }
  };
  const visitPackage = (directory: string) => {
    const relative = relativePath(root, directory);
    if (visited.has(relative)) return;
    visited.add(relative);
    const full = path.join(root, relative);
    if (!fs.existsSync(path.join(full, "package.json"))) {
      throw new Error(
        `Local dependency ${relative} is missing package.json; include it in workspace-seed.`,
      );
    }
    const walk = (directoryPath: string) => {
      for (const entry of fs.readdirSync(directoryPath, { withFileTypes: true })) {
        if (entry.name === "node_modules" || entry.name === ".git") continue;
        const source = path.join(directoryPath, entry.name);
        if (entry.isSymbolicLink()) {
          throw new Error(`Unsupported symbolic dependency input: ${source}`);
        }
        if (entry.isDirectory()) walk(source);
        else add(relativePath(root, source));
      }
    };
    walk(full);
    visitManifest(relativePath(root, path.join(full, "package.json")));
  };

  visitManifest("package.json");
  return new Map([...files.entries()].sort(([left], [right]) => left.localeCompare(right)));
}

function copyDependencyInputs(source: string, target: string) {
  for (const [relative, contents] of dependencyInputs(source)) {
    const output = path.join(target, relative);
    fs.mkdirSync(path.dirname(output), { recursive: true });
    fs.writeFileSync(output, contents);
  }
  const patches = path.join(source, "patches");
  if (fs.existsSync(patches) && fs.statSync(patches).isDirectory()) {
    fs.cpSync(patches, path.join(target, "patches"), { recursive: true, force: true });
  }
}

function main() {
  const args = parseArgs(process.argv.slice(2));
  if (!args.fixture || !args.repo_out) {
    throw new Error("--fixture and --repo-out are required.");
  }
  const fixture = path.resolve(args.fixture);
  const repo = path.resolve(args.repo_out);
  const workspaceSource = args.workspace_source
    ? findWorkspaceRoot(path.resolve(args.workspace_source))
    : defaultWorkspaceSource();
  const specPath = String(args.spec_path ?? DEFAULT_SPEC_PATH)
    .replaceAll("\\", "/")
    .replace(/^\/+|\/+$/g, "");

  assertEmptyOrMissing(repo);
  fs.mkdirSync(repo, { recursive: true });
  copyDependencyInputs(workspaceSource, repo);

  copyTree(path.join(fixture, "base"), path.join(repo, specPath));
  git(repo, ["init", "-b", "main"]);
  git(repo, ["config", "user.email", "assessment-eval@example.com"]);
  git(repo, ["config", "user.name", "Assessment Eval"]);
  git(repo, ["config", "core.autocrlf", "false"]);
  git(repo, ["add", "-A"]);
  git(repo, ["commit", "-m", "baseline"]);
  const baseSha = git(repo, ["rev-parse", "HEAD"]);
  git(repo, ["branch", "baseline", "HEAD"]);

  fs.rmSync(path.join(repo, specPath), { recursive: true, force: true });
  copyTree(path.join(fixture, "head"), path.join(repo, specPath));
  git(repo, ["add", "-A"]);
  git(repo, ["commit", "-m", "candidate-change"]);
  const headSha = git(repo, ["rev-parse", "HEAD"]);
  const metadata = { baseSha, headSha, baselineRef: "baseline", specPath };
  fs.writeFileSync(
    path.join(repo, ".git", "fixture-meta.json"),
    `${JSON.stringify(metadata, null, 2)}\n`,
  );
  console.log(JSON.stringify(metadata));
}

try {
  main();
} catch (error) {
  console.error(error instanceof Error ? error.stack : String(error));
  process.exitCode = 1;
}
