import fs from "node:fs";
import path from "node:path";
import YAML from "yaml";
import { isRecord, readJsonObject } from "./cli.ts";

const SECTIONS = [
  "dependencies",
  "devDependencies",
  "optionalDependencies",
  "peerDependencies",
] as const;
const CONFIG_FILES = [
  "package.json",
  "pnpm-lock.yaml",
  "package-lock.json",
  "pnpm-workspace.yaml",
  ".npmrc",
  ".pnpmfile.cjs",
  "pnpmfile.cjs",
  ".pnpmfile.mjs",
  "pnpmfile.mjs",
];

function workspaceTargetName(name: string, specifier: string): string {
  const value = specifier.slice("workspace:".length);
  const alias = /^(@[^/]+\/[^@]+|[^@]+)@(?:\*|\^|~|[<>=]|\d)/.exec(value);
  return alias?.[1] ?? name;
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

/** Snapshot all installation inputs before hashing or copying, including local package sources. */
export function dependencyInputs(root: string): Map<string, Buffer> {
  const files = new Map<string, Buffer>();
  const add = (file: string) => {
    if (fs.existsSync(path.join(root, file)))
      files.set(file, fs.readFileSync(path.join(root, file)));
  };
  const addPatches = (patches: unknown) => {
    if (!isRecord(patches)) return;
    for (const patch of Object.values(patches)) {
      if (typeof patch !== "string") throw new Error("Unsupported pnpm patch path.");
      const file = relativePath(root, patch);
      add(file);
      if (!files.has(file)) throw new Error(`Missing pnpm patch: ${file}`);
    }
  };
  for (const file of CONFIG_FILES) add(file);
  const manifest = readJsonObject(path.join(root, "package.json"));
  if (isRecord(manifest.pnpm)) addPatches(manifest.pnpm.patchedDependencies);
  const workspacePath = path.join(root, "pnpm-workspace.yaml");
  if (fs.existsSync(workspacePath)) {
    const workspace: unknown = YAML.parse(fs.readFileSync(workspacePath, "utf8"));
    if (!isRecord(workspace)) throw new Error(`Invalid pnpm workspace in ${workspacePath}.`);
    const patterns = workspace.packages;
    if (!Array.isArray(patterns) || !patterns.every((pattern) => typeof pattern === "string")) {
      throw new Error(`Expected pnpm workspace package patterns in ${workspacePath}.`);
    }
    const include = patterns.filter((pattern) => !pattern.startsWith("!"));
    const exclude = [
      "**/node_modules/**",
      "**/.git/**",
      ...patterns.filter((p) => p.startsWith("!")).map((p) => `${p.slice(1)}/package.json`),
    ];
    for (const manifest of fs.globSync(
      include.map((pattern) => `${pattern}/package.json`),
      { cwd: root, exclude },
    )) {
      add(relativePath(root, manifest));
    }
    addPatches(workspace.patchedDependencies);
  }

  const visited = new Set<string>();
  const visitPackage = (directory: string) => {
    const relative = relativePath(root, directory);
    if (visited.has(relative)) return;
    visited.add(relative);
    const full = path.join(root, relative);
    if (!fs.existsSync(path.join(full, "package.json"))) {
      throw new Error(
        `Local dependency ${relative} is missing package.json; include it in the sparse checkout.`,
      );
    }
    const walk = (dir: string) => {
      for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
        if (entry.name === "node_modules" || entry.name === ".git") continue;
        const source = path.join(dir, entry.name);
        if (entry.isSymbolicLink())
          throw new Error(`Unsupported symbolic dependency input: ${source}`);
        if (entry.isDirectory()) walk(source);
        else add(relativePath(root, source));
      }
    };
    walk(full);
    visitManifest(relativePath(root, path.join(full, "package.json")));
  };
  const visitManifest = (file: string) => {
    const manifest = readJsonObject(path.join(root, file));
    for (const section of SECTIONS) {
      const dependencies = manifest[section];
      if (!isRecord(dependencies)) continue;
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
            const value: unknown = JSON.parse(files.get(candidate)!.toString("utf8"));
            return isRecord(value) && value.name === targetName;
          });
          if (!dependency)
            throw new Error(
              `Workspace dependency ${name} (${targetName}) is unavailable in ${root}.`,
            );
          visitPackage(path.dirname(path.join(root, dependency)));
        }
      }
    }
  };
  visitManifest("package.json");
  return new Map([...files.entries()].sort(([a], [b]) => a.localeCompare(b)));
}
