import { spawnSync } from "node:child_process";
import crypto from "node:crypto";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";
import YAML from "yaml";
import { isRecord } from "./cli.ts";
import { dependencyProcessCommand, pnpmCommand } from "./pnpm-command.ts";
import { dependencyInputs } from "./dependency-inputs.ts";
import { withDependencyLock } from "./dependency-lock.ts";
import { atomicWriteJson } from "./workflow-state.ts";

type AssessmentPackageManager = import("./runtime-types.ts").AssessmentPackageManager;

type ProcessCommand = import("./runtime-types.ts").ProcessCommand;

export { dependencyProcessCommand } from "./pnpm-command.ts";

export const REQUIRED_TOOLCHAIN_PACKAGES = [
  "@typespec/compiler",
  "@typespec/openapi3",
  "@azure-tools/typespec-autorest",
  "@azure-tools/typespec-azure-resource-manager",
  "@azure-tools/typespec-client-generator-core",
];

function readJson(file: string) {
  const value = JSON.parse(fs.readFileSync(file, "utf8")) as unknown;
  if (!isRecord(value)) throw new Error(`${file} must contain a JSON object.`);
  return value;
}

function sha256(parts: (string | NodeJS.ArrayBufferView)[]) {
  const hash = crypto.createHash("sha256");
  for (const part of parts) hash.update(part);
  return hash.digest("hex");
}

function declaredManager(value: unknown) {
  if (!value) return null;
  if (typeof value !== "string") {
    throw new Error("packageManager declaration must be a string.");
  }
  const match = /^(npm|pnpm)@(\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?)(?:\+sha\d+\..+)?$/.exec(value);
  if (!match) {
    throw new Error(
      `Unsupported packageManager declaration ${JSON.stringify(value)}; expected npm@<exact-version> or pnpm@<exact-version>.`,
    );
  }
  return {
    name: match[1] as "npm" | "pnpm",
    version: match[2],
  };
}

export function detectPackageManager(root: string): AssessmentPackageManager {
  const packagePath = path.join(root, "package.json");
  if (!fs.existsSync(packagePath)) {
    throw new Error(`Root package.json is unavailable in ${root}.`);
  }
  const manifest = readJson(packagePath);
  const declared = declaredManager(manifest.packageManager);
  const lockFiles = {
    npm: path.join(root, "package-lock.json"),
    pnpm: path.join(root, "pnpm-lock.yaml"),
  };
  const available = Object.entries(lockFiles)
    .filter(([, file]) => fs.existsSync(file))
    .map(([name]) => name as "npm" | "pnpm");
  if (declared) {
    if (!available.includes(declared.name)) {
      throw new Error(
        `${declared.name} is declared in package.json but ${path.basename(lockFiles[declared.name])} is unavailable in ${root}.`,
      );
    }
    return {
      ...declared,
      lockFile: path.basename(lockFiles[declared.name]),
      lockPath: lockFiles[declared.name],
      packagePath,
    };
  }
  if (available.length !== 1) {
    throw new Error(
      available.length
        ? `Multiple package-manager lockfiles are present in ${root}; add an exact packageManager declaration.`
        : `No supported package-manager lockfile is available in ${root}.`,
    );
  }
  if (available[0] === "pnpm") {
    throw new Error(
      `pnpm-lock.yaml requires an exact packageManager declaration in ${packagePath}.`,
    );
  }
  return {
    name: "npm",
    version: null,
    lockFile: "package-lock.json",
    lockPath: lockFiles.npm,
    packagePath,
  };
}

export function dependencyFingerprint(
  root: string,
  manager: AssessmentPackageManager = detectPackageManager(root),
  pnpmVersion = manager.name === "pnpm" ? manager.version : hostPnpmVersion(),
) {
  return fingerprintInputs(dependencyInputs(root), manager, pnpmVersion);
}

function fingerprintInputs(
  files: Map<string, Buffer>,
  manager: AssessmentPackageManager,
  pnpmVersion: string | null,
) {
  const configFiles = [
    path.join(os.homedir(), ".npmrc"),
    path.join(os.homedir(), ".config", "pnpm", "rc"),
    ...(process.env.LOCALAPPDATA
      ? [path.join(process.env.LOCALAPPDATA, "pnpm", "config", "rc")]
      : []),
    process.env.npm_config_userconfig,
    process.env.NPM_CONFIG_USERCONFIG,
    process.env.npm_config_globalconfig,
    process.env.NPM_CONFIG_GLOBALCONFIG,
  ].filter((file): file is string => !!file);
  const environment = Object.entries(process.env)
    .filter(([name]) => /^(npm_config_|pnpm_|node_options$)/i.test(name))
    .sort(([a], [b]) => a.localeCompare(b));
  const report: unknown = process.platform === "linux" ? process.report.getReport() : undefined;
  const libc =
    isRecord(report) && isRecord(report.header)
      ? (report.header.glibcVersionRuntime ?? "musl")
      : undefined;
  return sha256([
    JSON.stringify({
      schema: 1,
      sourceManager: manager.name,
      pnpmVersion,
      node: process.version,
      platform: process.platform,
      arch: process.arch,
      libc,
      profile: [
        "install",
        "--frozen-lockfile",
        "--ignore-scripts",
        "--ignore-pnpmfile",
        "--prod=false",
      ],
      environment,
    }),
    ...configFiles.flatMap((file) => [
      file,
      "\0",
      fs.existsSync(file) ? fs.readFileSync(file) : "<absent>",
      "\0",
    ]),
    ...[...files].flatMap(([file, bytes]) => [file, "\0", bytes, "\0"]),
  ]);
}

function hostPnpmVersion(): string {
  const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..", "..", "..", "..");
  const manager = detectPackageManager(root);
  if (manager.name !== "pnpm" || !manager.version) {
    throw new Error(
      "The assessment host must declare an exact pnpm version for legacy lockfile conversion.",
    );
  }
  return manager.version;
}

function resolvedVersion(value: unknown) {
  const raw =
    typeof value === "string"
      ? value
      : isRecord(value) && typeof value.version === "string"
        ? value.version
        : undefined;
  return /^(\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?)/.exec(raw ?? "")?.[1];
}

function expectedVersions(manager: AssessmentPackageManager): Map<string, string | undefined> {
  if (manager.name === "npm") {
    const lock = readJson(manager.lockPath);
    const packages = isRecord(lock.packages) ? lock.packages : {};
    return new Map(
      REQUIRED_TOOLCHAIN_PACKAGES.map((packageName) => {
        const item = packages[`node_modules/${packageName}`];
        return [
          packageName,
          isRecord(item) && typeof item.version === "string" ? item.version : undefined,
        ];
      }),
    );
  }
  const documents = YAML.parseAllDocuments(fs.readFileSync(manager.lockPath, "utf8"));

  const dependencies: Record<string, unknown> = documents.reduce(
    (all, document) => {
      if (document.errors.length) throw document.errors[0];
      const value = document.toJS() as unknown;
      const importers = isRecord(value) && isRecord(value.importers) ? value.importers : {};
      const importer = isRecord(importers["."]) ? importers["."] : {};
      return {
        ...all,
        ...(isRecord(importer.dependencies) ? importer.dependencies : {}),
        ...(isRecord(importer.devDependencies) ? importer.devDependencies : {}),
        ...(isRecord(importer.optionalDependencies) ? importer.optionalDependencies : {}),
      };
    },
    {} as Record<string, unknown>,
  );
  return new Map(
    REQUIRED_TOOLCHAIN_PACKAGES.map((packageName) => [
      packageName,
      resolvedVersion(dependencies[packageName]),
    ]),
  );
}

export function preflightToolchain(
  root: string,
  manager: AssessmentPackageManager = detectPackageManager(root),
) {
  const expected = expectedVersions(manager);

  const failures: string[] = [];
  for (const packageName of REQUIRED_TOOLCHAIN_PACKAGES) {
    const expectedVersion = expected.get(packageName);
    const packagePath = path.join(root, "node_modules", ...packageName.split("/"), "package.json");
    if (!expectedVersion) {
      failures.push(`${packageName} is absent from ${manager.lockFile}`);
      continue;
    }
    if (!fs.existsSync(packagePath)) {
      failures.push(`${packageName} is not installed`);
      continue;
    }
    const installedManifest = readJson(packagePath);
    const installedValue = installedManifest.version;
    const installed = typeof installedValue === "string" ? installedValue : undefined;
    if (installed !== expectedVersion) {
      failures.push(
        `${packageName} installed version ${installed} does not match lock version ${expectedVersion}`,
      );
    }
    for (const entry of [installedManifest.main, installedManifest.tspMain]) {
      if (
        typeof entry === "string" &&
        !fs.existsSync(path.resolve(path.dirname(packagePath), entry))
      ) {
        failures.push(`${packageName} entry point ${entry} is not installed`);
      }
    }
  }
  if (failures.length) throw new Error(failures.join("\n"));
  return {
    manager: manager.name,
    managerVersion: manager.version,
    packages: Object.fromEntries(expected),
  };
}

export function dependencyInstallCommand(
  manager: {
    name: "pnpm";
    version?: string | null;
  },
  { storeDir, offline = false }: { storeDir?: string; offline?: boolean } = {},
): ProcessCommand {
  if (!manager.version) throw new Error("pnpm installation requires a version.");
  if (!storeDir) throw new Error("pnpm installation requires a store directory.");
  return pnpmCommand(manager.version, [
    "install",
    ...(offline ? ["--offline"] : []),
    "--frozen-lockfile",
    "--ignore-scripts",
    "--ignore-pnpmfile",
    "--prod=false",
    "--store-dir",
    storeDir,
  ]);
}

function runInstall(
  command: ProcessCommand,
  { cwd, log, env }: { cwd: string; log: string; env: NodeJS.ProcessEnv },
) {
  const processCommand = dependencyProcessCommand(command, { env });
  const result = spawnSync(processCommand.executable, processCommand.args, {
    cwd,
    encoding: "utf8",
    maxBuffer: 64 * 1024 * 1024,
    env,
  });
  fs.writeFileSync(
    log,
    [result.stdout, result.stderr, result.error?.message].filter(Boolean).join("\n"),
  );
  if (result.status !== 0) {
    throw new Error(
      `${path.basename(command.executable)} dependency command failed with exit code ${result.status ?? "unknown"}; see ${log}.\n${[result.stdout, result.stderr, result.error?.message].filter(Boolean).join("\n").split(/\r?\n/).slice(-20).join("\n")}`,
    );
  }
}

export function dependencyCacheRoot(): string {
  if (process.env.AZSDK_ASSESSMENT_CACHE_DIR)
    return path.resolve(process.env.AZSDK_ASSESSMENT_CACHE_DIR);
  const parent =
    process.platform === "win32"
      ? (process.env.LOCALAPPDATA ?? path.join(os.homedir(), "AppData", "Local"))
      : process.platform === "darwin"
        ? path.join(os.homedir(), "Library", "Caches")
        : (process.env.XDG_CACHE_HOME ?? path.join(os.homedir(), ".cache"));
  return path.join(parent, "azure-typespec-assessment");
}

function environmentStats(root: string) {
  let fileCount = 0;
  let totalBytes = 0;
  const walk = (directory: string) => {
    for (const entry of fs.readdirSync(directory, { withFileTypes: true })) {
      const file = path.join(directory, entry.name);
      if (entry.isSymbolicLink()) continue;
      if (entry.isDirectory()) walk(file);
      else {
        fileCount++;
        totalBytes += fs.statSync(file).size;
      }
    }
  };
  walk(root);
  return { fileCount, totalBytes };
}

function packageLayoutHash(root: string): string {
  const hash = crypto.createHash("sha256");
  const entryType = (entry: fs.Dirent) =>
    entry.isSymbolicLink()
      ? "link"
      : entry.isDirectory()
        ? "directory"
        : entry.isFile()
          ? "file"
          : "other";
  const recordNodeModules = (directory: string, prefix: string) => {
    if (!fs.existsSync(directory)) {
      hash.update(`missing\0${prefix}\0`);
      return;
    }
    for (const entry of fs
      .readdirSync(directory, { withFileTypes: true })
      .sort((left, right) => left.name.localeCompare(right.name))) {
      if (entry.name === ".pnpm" || entry.name === ".modules.yaml") continue;
      const file = path.join(directory, entry.name);
      const relative = `${prefix}/${entry.name}`;
      hash.update(`${entryType(entry)}\0${relative}\0`);
      if (entry.name.startsWith("@") && entry.isDirectory() && !entry.isSymbolicLink()) {
        for (const child of fs
          .readdirSync(file, { withFileTypes: true })
          .sort((left, right) => left.name.localeCompare(right.name))) {
          hash.update(`${entryType(child)}\0${relative}/${child.name}\0`);
        }
      } else if (entry.name === ".bin" && entry.isDirectory()) {
        for (const child of fs
          .readdirSync(file, { withFileTypes: true })
          .sort((left, right) => left.name.localeCompare(right.name))) {
          hash.update(`${entryType(child)}\0${relative}/${child.name}\0`);
        }
      }
    }
  };
  const modulesFile = path.join(root, ".modules.yaml");
  hash.update(fs.existsSync(modulesFile) ? fs.readFileSync(modulesFile) : "<missing-modules-yaml>");
  hash.update("\0");
  recordNodeModules(root, "node_modules");
  const virtualStore = path.join(root, ".pnpm");
  if (!fs.existsSync(virtualStore)) {
    hash.update("missing\0node_modules/.pnpm\0");
  } else {
    for (const entry of fs
      .readdirSync(virtualStore, { withFileTypes: true })
      .sort((left, right) => left.name.localeCompare(right.name))) {
      if (!entry.isDirectory()) continue;
      const relative = `node_modules/.pnpm/${entry.name}`;
      hash.update(`snapshot\0${relative}\0`);
      recordNodeModules(
        path.join(virtualStore, entry.name, "node_modules"),
        `${relative}/node_modules`,
      );
    }
  }
  return hash.digest("hex");
}

function verifyPnpmMetadata(environment: string) {
  const file = path.join(environment, "node_modules", ".modules.yaml");
  if (!fs.existsSync(file)) throw new Error("Missing pnpm installation metadata.");
  const metadata: unknown = YAML.parse(fs.readFileSync(file, "utf8"));
  if (!isRecord(metadata) || typeof metadata.layoutVersion !== "number") {
    throw new Error("Invalid pnpm installation metadata.");
  }
}

function verifyImportedLock(
  environment: string,
  original: AssessmentPackageManager,
  preserveIntegrity = false,
) {
  const imported = expectedVersions({
    ...original,
    name: "pnpm",
    lockFile: "pnpm-lock.yaml",
    lockPath: path.join(environment, "pnpm-lock.yaml"),
  });
  for (const [name, version] of expectedVersions(original)) {
    if (!version || imported.get(name) !== version) {
      throw new Error(
        `pnpm import changed locked toolchain ${name}: expected ${version}, got ${imported.get(name)}.`,
      );
    }
  }
  const source = readJson(original.lockPath);
  if (!isRecord(source.packages))
    throw new Error("Legacy lockfile must contain a packages table (lockfile v2 or v3).");
  const allowed = new Set(
    Object.entries(source.packages).flatMap(([location, value]) => {
      if (
        !location.includes("node_modules/") ||
        !isRecord(value) ||
        typeof value.version !== "string"
      )
        return [];
      return [`${location.split("node_modules/").at(-1)}@${value.version}`];
    }),
  );
  const integrities = new Map<string, Set<string>>();
  for (const [location, value] of Object.entries(source.packages)) {
    if (
      !location.includes("node_modules/") ||
      !isRecord(value) ||
      typeof value.version !== "string" ||
      typeof value.integrity !== "string"
    )
      continue;
    const key = `${location.split("node_modules/").at(-1)}@${value.version}`;
    const values = integrities.get(key) ?? new Set<string>();
    values.add(value.integrity);
    integrities.set(key, values);
  }
  const lockPath = path.join(environment, "pnpm-lock.yaml");
  const documents = YAML.parseAllDocuments(fs.readFileSync(lockPath, "utf8"));
  let changed = false;
  for (const document of documents) {
    if (document.errors.length) throw document.errors[0];
    const value: unknown = document.toJS();
    if (!isRecord(value) || !isRecord(value.packages)) continue;
    const rootImporter = isRecord(value.importers) ? value.importers["."] : undefined;
    // pnpm 12 writes its own executable into a separate lockfile document.
    if (
      isRecord(rootImporter) &&
      isRecord(rootImporter.packageManagerDependencies) &&
      !rootImporter.dependencies &&
      !rootImporter.devDependencies &&
      !rootImporter.optionalDependencies
    )
      continue;
    for (const [key, pkg] of Object.entries(value.packages)) {
      const match = /^(@[^/]+\/[^@]+|[^@]+)@(\d+\.\d+\.\d+(?:-[^(:]+)?)/.exec(key);
      if (match && !allowed.has(`${match[1]}@${match[2]}`)) {
        throw new Error(
          `pnpm import resolved ${key} outside the original package-lock.json. Refusing dependency drift.`,
        );
      }
      const expected = match && integrities.get(`${match[1]}@${match[2]}`);
      if (
        expected &&
        (!isRecord(pkg) ||
          !isRecord(pkg.resolution) ||
          typeof pkg.resolution.integrity !== "string" ||
          !expected.has(pkg.resolution.integrity))
      ) {
        if (!preserveIntegrity || expected.size !== 1) {
          throw new Error(
            `pnpm import changed locked integrity for ${key}. Refusing dependency drift.`,
          );
        }
        // Mirrors can supply a different SRI algorithm. Preserve the original checksum
        // so the frozen install must verify the downloaded tarball against that lock.
        document.setIn(["packages", key, "resolution", "integrity"], [...expected][0]);
        changed = true;
      }
    }
  }
  if (changed)
    fs.writeFileSync(lockPath, documents.map((document) => document.toString()).join("\n"));
}

type DependencyRunner = (
  command: ProcessCommand,
  options: { cwd: string; log: string; env: NodeJS.ProcessEnv },
) => void | Promise<void>;

const verifiedEnvironments = new Set<string>();

export async function ensureDependencies({
  worktree,
  work,
  cacheDir = dependencyCacheRoot(),
  pnpmVersion,
  runCommand = runInstall,
  log = console.error,
  lockTimeoutMs,
}: {
  worktree: string;
  work: string;
  cacheDir?: string;
  pnpmVersion?: string;
  runCommand?: DependencyRunner;
  log?: (message: string) => void;
  lockTimeoutMs?: number;
}): Promise<import("./runtime-types.ts").DependencySetup> {
  const started = performance.now();
  const manager = detectPackageManager(worktree);
  const version = manager.name === "pnpm" ? manager.version : (pnpmVersion ?? hostPnpmVersion());
  if (!version) throw new Error("An exact pnpm version is required.");
  const files = dependencyInputs(worktree);
  const fingerprint = fingerprintInputs(files, manager, version);
  const cache = path.join(path.resolve(cacheDir), "v1");
  const entry = path.join(cache, "environments", fingerprint);
  fs.mkdirSync(entry, { recursive: true });
  fs.mkdirSync(path.join(work, "logs"), { recursive: true });
  const logPrefix = path.join(work, "logs", `dependencies-${path.basename(worktree)}`);
  const env = {
    ...process.env,
    CI: "true",
    NODE_ENV: "development",
    npm_config_cache: path.join(cache, "npm-exec"),
  };
  const lockStarted = performance.now();
  let lookupMs = 0;
  let lockWaitMs = 0;
  let importMs = 0;
  let installMs = 0;
  let verificationMs = 0;
  let invalidatedReason: string | undefined;
  const prepared = await withDependencyLock(
    path.join(cache, "locks", `${fingerprint}.lock`),
    async () => {
      lockWaitMs = Math.round(performance.now() - lockStarted);
      const lookupStarted = performance.now();
      const ready = path.join(entry, "ready.json");
      if (fs.existsSync(ready)) {
        try {
          const record = readJson(ready);
          if (
            record.schemaVersion !== 1 ||
            record.identity !== fingerprint ||
            typeof record.generation !== "string" ||
            !/^[0-9a-f-]{36}$/.test(record.generation) ||
            !isRecord(record.inputHashes) ||
            !isRecord(record.stats) ||
            typeof record.stats.fileCount !== "number" ||
            typeof record.stats.totalBytes !== "number" ||
            typeof record.packageLayoutHash !== "string" ||
            !/^[a-f0-9]{64}$/.test(record.packageLayoutHash)
          )
            throw new Error("Invalid dependency environment manifest.");
          const environment = path.join(entry, record.generation);
          verifyPnpmMetadata(environment);
          for (const file of files.keys()) {
            if (
              record.inputHashes[file] !== sha256([fs.readFileSync(path.join(environment, file))])
            ) {
              throw new Error(`Dependency input changed: ${file}`);
            }
          }
          if (
            typeof record.lockHash !== "string" ||
            record.lockHash !== sha256([fs.readFileSync(path.join(environment, "pnpm-lock.yaml"))])
          ) {
            throw new Error("Installed pnpm lockfile changed.");
          }
          if (manager.name === "npm") verifyImportedLock(environment, manager);
          preflightToolchain(environment, manager);
          const modules = path.join(environment, "node_modules");
          const layoutBefore = packageLayoutHash(modules);
          if (!verifiedEnvironments.has(environment) || layoutBefore !== record.packageLayoutHash) {
            const verificationStarted = performance.now();
            await runCommand(
              dependencyInstallCommand(
                { name: "pnpm", version },
                { storeDir: path.join(cache, "store"), offline: true },
              ),
              {
                cwd: environment,
                log: `${logPrefix}-verify.log`,
                env,
              },
            );
            verificationMs = Math.round(performance.now() - verificationStarted);
            preflightToolchain(environment, manager);
            verifyPnpmMetadata(environment);
            if (packageLayoutHash(modules) !== record.packageLayoutHash) {
              throw new Error("Installed dependency package layout changed.");
            }
            verifiedEnvironments.add(environment);
          }
          lookupMs = Math.round(performance.now() - lookupStarted);
          return {
            environment,
            reused: true,
            stats: { fileCount: record.stats.fileCount, totalBytes: record.stats.totalBytes },
          };
        } catch (error) {
          invalidatedReason = error instanceof Error ? error.message : String(error);
          log(`Rebuilding invalid dependency cache ${fingerprint}: ${invalidatedReason}`);
        }
      } else if (fs.readdirSync(entry).length) {
        invalidatedReason = "Incomplete dependency environment (no ready manifest).";
        log(`Recovering dependency cache ${fingerprint}: ${invalidatedReason}`);
      }
      lookupMs = Math.round(performance.now() - lookupStarted);
      // Install at the permanent generation path: moving a pnpm tree breaks Windows junctions.
      // Older generations remain untouched so an active assessment can finish using them.
      const generation = crypto.randomUUID();
      const environment = path.join(entry, generation);
      for (const [file, contents] of files) {
        const target = path.join(environment, file);
        fs.mkdirSync(path.dirname(target), { recursive: true });
        fs.writeFileSync(target, contents);
      }
      if (manager.name === "npm") {
        const manifestPath = path.join(environment, "package.json");
        const manifest = readJson(manifestPath);
        manifest.packageManager = `pnpm@${version}`;
        fs.writeFileSync(manifestPath, `${JSON.stringify(manifest, null, 2)}\n`);
        if (manifest.overrides) {
          fs.writeFileSync(
            path.join(environment, "pnpm-workspace.yaml"),
            YAML.stringify({ packages: ["."], overrides: manifest.overrides }),
          );
        }
        const importStarted = performance.now();
        await runCommand(
          pnpmCommand(version, ["import", "--ignore-scripts", "--ignore-pnpmfile"]),
          {
            cwd: environment,
            log: `${logPrefix}-import.log`,
            env,
          },
        );
        importMs = Math.round(performance.now() - importStarted);
        verifyImportedLock(environment, manager, true);
      }
      const installStarted = performance.now();
      await runCommand(
        dependencyInstallCommand(
          { name: "pnpm", version },
          { storeDir: path.join(cache, "store") },
        ),
        {
          cwd: environment,
          log: `${logPrefix}-install.log`,
          env,
        },
      );
      installMs = Math.round(performance.now() - installStarted);
      preflightToolchain(environment, manager);
      verifyPnpmMetadata(environment);
      const stats = environmentStats(path.join(environment, "node_modules"));
      const layoutHash = packageLayoutHash(path.join(environment, "node_modules"));
      atomicWriteJson(ready, {
        schemaVersion: 1,
        identity: fingerprint,
        generation,
        stats,
        packageLayoutHash: layoutHash,
        inputHashes: Object.fromEntries(
          [...files.keys()].map((file) => [
            file,
            sha256([fs.readFileSync(path.join(environment, file))]),
          ]),
        ),
        lockHash: sha256([fs.readFileSync(path.join(environment, "pnpm-lock.yaml"))]),
      });
      verifiedEnvironments.add(environment);
      return { environment, reused: false, stats };
    },
    { ...(lockTimeoutMs === undefined ? {} : { timeoutMs: lockTimeoutMs }), log },
  );
  const linkStarted = performance.now();
  const source = path.join(prepared.environment, "node_modules");
  const target = path.join(worktree, "node_modules");
  if (fs.existsSync(target) || fs.lstatSync(target, { throwIfNoEntry: false })) {
    if (fs.realpathSync(target) !== fs.realpathSync(source)) {
      throw new Error(
        `Refusing to replace existing dependency directory ${target}. Use a fresh assessment output.`,
      );
    }
  } else {
    fs.symlinkSync(source, target, process.platform === "win32" ? "junction" : "dir");
  }
  preflightToolchain(worktree, manager);
  return {
    manager: "pnpm",
    managerVersion: version,
    lockFile: "pnpm-lock.yaml",
    sourceLockFile: manager.lockFile,
    installMode: manager.name === "npm" ? "imported-package-lock" : "native-pnpm",
    fingerprint,
    cacheState: prepared.reused ? "hit" : invalidatedReason ? "rebuilt" : "miss",
    ...(invalidatedReason ? { invalidatedReason } : {}),
    reused: prepared.reused,
    lookupMs,
    lockWaitMs,
    importMs,
    installMs,
    verificationMs,
    linkMs: Math.round(performance.now() - linkStarted),
    reusedFiles: prepared.reused ? prepared.stats.fileCount : 0,
    reusedBytes: prepared.reused ? prepared.stats.totalBytes : 0,
    durationMs: Math.round(performance.now() - started),
  };
}
