import { afterEach, assert, expect, test } from "vitest";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import {
  REQUIRED_TOOLCHAIN_PACKAGES,
  dependencyFingerprint,
  dependencyInstallCommand,
  dependencyProcessCommand,
  detectPackageManager,
  ensureDependencies,
  preflightToolchain,
} from "../scripts/package-manager.ts";
import { withDependencyLock } from "../scripts/dependency-lock.ts";
import YAML from "yaml";
import { spawnSync } from "node:child_process";
import { readJsonObject } from "../scripts/cli.ts";
import { pnpmCommand } from "../scripts/pnpm-command.ts";

const fixtures: string[] = [];
function fixture() {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), "assessment-package-manager-"));
  fixtures.push(root);
  return root;
}

afterEach(() => {
  for (const root of fixtures.splice(0)) fs.rmSync(root, { recursive: true, force: true });
});

function write(root: string, file: string, content: string) {
  const target = path.join(root, file);
  fs.mkdirSync(path.dirname(target), { recursive: true });
  fs.writeFileSync(target, content);
}

function packageManifest(packageManager?: string) {
  return JSON.stringify({
    name: "fixture",
    private: true,
    ...(packageManager ? { packageManager } : {}),
  });
}

void test("detects npm without changing the existing undeclared-manager contract", () => {
  const root = fixture();
  write(root, "package.json", packageManifest());
  write(root, "package-lock.json", JSON.stringify({ lockfileVersion: 3, packages: {} }));
  assert.deepEqual(detectPackageManager(root), {
    name: "npm",
    version: null,
    lockFile: "package-lock.json",
    lockPath: path.join(root, "package-lock.json"),
    packagePath: path.join(root, "package.json"),
  });
});

void test("detects an exact pnpm declaration and lockfile", () => {
  const root = fixture();
  write(root, "package.json", packageManifest("pnpm@11.8.0"));
  write(root, "pnpm-lock.yaml", "lockfileVersion: '9.0'\nimporters:\n  .: {}\n");
  assert.equal(detectPackageManager(root).name, "pnpm");
  assert.equal(detectPackageManager(root).version, "11.8.0");
});

void test("rejects ambiguous and unsupported package-manager inputs", () => {
  const ambiguous = fixture();
  write(ambiguous, "package.json", packageManifest());
  write(ambiguous, "package-lock.json", "{}");
  write(ambiguous, "pnpm-lock.yaml", "lockfileVersion: '9.0'\n");
  assert.throws(() => detectPackageManager(ambiguous), /Multiple package-manager lockfiles/);

  const unsupported = fixture();
  write(unsupported, "package.json", packageManifest("yarn@4.0.0"));
  write(unsupported, "yarn.lock", "");
  assert.throws(() => detectPackageManager(unsupported), /Unsupported packageManager/);

  const undeclaredPnpm = fixture();
  write(undeclaredPnpm, "package.json", packageManifest());
  write(undeclaredPnpm, "pnpm-lock.yaml", "lockfileVersion: '9.0'\n");
  assert.throws(() => detectPackageManager(undeclaredPnpm), /exact packageManager declaration/);
});

void test("dependency fingerprints include pnpm workspace configuration", () => {
  const root = fixture();
  write(root, "package.json", packageManifest("pnpm@11.8.0"));
  write(root, "pnpm-lock.yaml", "lockfileVersion: '9.0'\nimporters:\n  .: {}\n");
  write(root, "pnpm-workspace.yaml", "packages: []\n");
  const manager = detectPackageManager(root);
  const before = dependencyFingerprint(root, manager);
  write(root, "pnpm-workspace.yaml", "packages:\n  - tools/*\n");
  assert.notEqual(dependencyFingerprint(root, manager), before);
  const updated = dependencyFingerprint(root, manager);
  write(root, ".npmrc", "node-linker=hoisted\n");
  assert.notEqual(dependencyFingerprint(root, manager), updated);
  assert.notEqual(
    dependencyFingerprint(root, manager, "11.8.0"),
    dependencyFingerprint(root, manager, "12.6.0"),
  );
});

void test("builds frozen installs with lifecycle scripts disabled", () => {
  const pnpm = dependencyInstallCommand({ name: "pnpm", version: "11.8.0" }, { storeDir: "store" });
  assert.deepEqual(pnpm.args, [
    "--yes",
    "pnpm@11.8.0",
    "install",
    "--frozen-lockfile",
    "--ignore-scripts",
    "--ignore-pnpmfile",
    "--prod=false",
    "--store-dir",
    "store",
  ]);
});

function lockedWorkspace(root: string, legacy = false, compilerVersion = "1.14.0") {
  const versions = Object.fromEntries(
    REQUIRED_TOOLCHAIN_PACKAGES.map((name) => [name, compilerVersion]),
  );
  write(
    root,
    "package.json",
    JSON.stringify({
      name: "fixture",
      private: true,
      ...(legacy ? {} : { packageManager: "pnpm@11.8.0" }),
      devDependencies: versions,
    }),
  );
  if (legacy) {
    write(
      root,
      "package-lock.json",
      JSON.stringify({
        lockfileVersion: 3,
        packages: Object.fromEntries(
          Object.entries(versions).map(([name, version]) => [`node_modules/${name}`, { version }]),
        ),
      }),
    );
  } else {
    writePnpmLock(root, versions);
  }
}

function writePnpmLock(root: string, versions: Record<string, string>) {
  write(
    root,
    "pnpm-lock.yaml",
    YAML.stringify({
      lockfileVersion: "9.0",
      importers: {
        ".": {
          devDependencies: Object.fromEntries(
            Object.entries(versions).map(([name, version]) => [
              name,
              { specifier: version, version },
            ]),
          ),
        },
      },
    }),
  );
}

const fakeInstall: NonNullable<Parameters<typeof ensureDependencies>[0]["runCommand"]> = (
  command,
  { cwd },
) => {
  const manifest = JSON.parse(fs.readFileSync(path.join(cwd, "package.json"), "utf8")) as {
    devDependencies: Record<string, string>;
  };
  if (command.args.includes("import")) {
    writePnpmLock(cwd, manifest.devDependencies);
    return;
  }
  for (const [name, version] of Object.entries(manifest.devDependencies)) {
    write(cwd, path.join("node_modules", name, "package.json"), JSON.stringify({ name, version }));
  }
  write(
    cwd,
    path.join("node_modules", "transitive-package", "package.json"),
    JSON.stringify({ name: "transitive-package", version: "1.0.0" }),
  );
  write(cwd, path.join("node_modules", "transitive-package", "index.js"), "export {};\n");
  write(cwd, path.join("node_modules", ".modules.yaml"), "layoutVersion: 5\n");
};

function options(worktree: string, cacheDir: string) {
  return {
    worktree,
    work: fixture(),
    cacheDir,
    pnpmVersion: "11.8.0",
    runCommand: fakeInstall,
    log: () => {},
  };
}

void test("one installation serves both sides and later runs without copying node_modules", async () => {
  const cache = fixture();
  const roots = [fixture(), fixture(), fixture()];
  let installs = 0;
  const results = [];
  for (const root of roots) {
    lockedWorkspace(root);
    results.push(
      await ensureDependencies({
        ...options(root, cache),
        runCommand: (command, args) => {
          installs++;
          return fakeInstall(command, args);
        },
      }),
    );
  }
  assert.equal(installs, 1);
  assert.deepEqual(
    results.map((result) => result.cacheState),
    ["miss", "hit", "hit"],
  );
  assert.equal(results[1].reused, true);
  assert.ok(results[1].reusedFiles > 0);
  assert.ok(results[1].reusedBytes > 0);
  assert.equal(
    fs.realpathSync(path.join(roots[0], "node_modules")),
    fs.realpathSync(path.join(roots[2], "node_modules")),
  );
  assert.equal(fs.lstatSync(path.join(roots[1], "node_modules")).isSymbolicLink(), true);
});

void test("legacy base and target use pnpm import once and retain their own locked versions", async () => {
  const cache = fixture();
  const commands: string[][] = [];
  for (const root of [fixture(), fixture()]) {
    lockedWorkspace(root, true);
    const original = fs.readFileSync(path.join(root, "package.json"), "utf8");
    const result = await ensureDependencies({
      ...options(root, cache),
      runCommand: (command, args) => {
        commands.push(command.args);
        return fakeInstall(command, args);
      },
    });
    assert.equal(result.manager, "pnpm");
    assert.equal(result.sourceLockFile, "package-lock.json");
    assert.equal(result.installMode, "imported-package-lock");
    assert.equal(preflightToolchain(root).packages["@typespec/compiler"], "1.14.0");
    assert.equal(fs.readFileSync(path.join(root, "package.json"), "utf8"), original);
    assert.equal(fs.existsSync(path.join(root, "pnpm-lock.yaml")), false);
  }
  assert.equal(commands.length, 2);
  assert.ok(commands[0].includes("import"));
  assert.ok(commands[1].includes("--frozen-lockfile"));
  assert.ok(
    commands.every((args) => args.includes("pnpm@11.8.0") && args.includes("--ignore-scripts")),
  );
});

void test("legacy conversion refuses a different toolchain before installation or publication", async () => {
  const root = fixture();
  lockedWorkspace(root, true);
  await expect(
    ensureDependencies({
      ...options(root, fixture()),
      runCommand: (_command, { cwd }) =>
        writePnpmLock(cwd, {
          ...Object.fromEntries(REQUIRED_TOOLCHAIN_PACKAGES.map((name) => [name, "1.14.0"])),
          "@typespec/compiler": "1.18.0",
        }),
    }),
  ).rejects.toThrow(/changed locked toolchain/);
  assert.equal(fs.existsSync(path.join(root, "node_modules")), false);
});

void test("legacy conversion preserves the original tarball integrity when a mirror changes SRI algorithms", async () => {
  const cache = fixture();
  for (const root of [fixture(), fixture()]) {
    lockedWorkspace(root, true);
    const lockPath = path.join(root, "package-lock.json");
    const lock = readJsonObject(lockPath);
    lock.packages = {
      ...(readJsonObject(lockPath).packages as Record<string, unknown>),
      "node_modules/transitive": { version: "1.0.0", integrity: "sha512-original" },
    };
    fs.writeFileSync(lockPath, JSON.stringify(lock));
    const result = await ensureDependencies({
      ...options(root, cache),
      runCommand: async (command, args) => {
        await fakeInstall(command, args);
        const pnpmLock = path.join(args.cwd, "pnpm-lock.yaml");
        if (command.args.includes("import")) {
          fs.appendFileSync(
            pnpmLock,
            "\npackages:\n  transitive@1.0.0:\n    resolution:\n      integrity: sha1-mirror\n",
          );
        } else {
          const contents = fs.readFileSync(pnpmLock, "utf8");
          assert.ok(contents.includes("sha512-original"));
          assert.equal(contents.includes("sha1-mirror"), false);
        }
      },
    });
    assert.equal(result.manager, "pnpm");
  }
});

void test("legacy conversion excludes pnpm's own lock document but rejects transitive version drift", async () => {
  const root = fixture();
  lockedWorkspace(root, true);
  await expect(
    ensureDependencies({
      ...options(root, fixture()),
      runCommand: async (command, args) => {
        if (!command.args.includes("import")) return assert.fail("must reject before installing");
        await fakeInstall(command, args);
        const file = path.join(args.cwd, "pnpm-lock.yaml");
        const imported = fs.readFileSync(file, "utf8");
        fs.writeFileSync(
          file,
          YAML.stringify({
            importers: { ".": { packageManagerDependencies: { pnpm: { version: "12.6.0" } } } },
            packages: { "pnpm@12.6.0": {} },
          }) +
            "\n---\n" +
            imported +
            "\npackages:\n  unpinned@9.0.0: {}\n",
        );
      },
    }),
  ).rejects.toThrow(/unpinned@9.0.0 outside/);
});

void test("different dependency identities never share an environment", async () => {
  const cache = fixture();
  const first = fixture(),
    second = fixture();
  lockedWorkspace(first, false, "1.13.0");
  lockedWorkspace(second, false, "1.14.0");
  const a = await ensureDependencies(options(first, cache));
  const b = await ensureDependencies(options(second, cache));
  assert.notEqual(a.fingerprint, b.fingerprint);
  assert.notEqual(
    fs.realpathSync(path.join(first, "node_modules")),
    fs.realpathSync(path.join(second, "node_modules")),
  );
});

void test("serializes concurrent cache population and rechecks after waiting", async () => {
  const cache = fixture();
  const first = fixture(),
    second = fixture();
  lockedWorkspace(first);
  lockedWorkspace(second);
  let installs = 0;
  const runCommand: typeof fakeInstall = async (command, args) => {
    installs++;
    await new Promise((resolve) => setTimeout(resolve, 50));
    await fakeInstall(command, args);
  };
  const results = await Promise.all([
    ensureDependencies({ ...options(first, cache), runCommand }),
    ensureDependencies({ ...options(second, cache), runCommand }),
  ]);
  assert.equal(installs, 1);
  assert.deepEqual(results.map((result) => result.reused).sort(), [false, true]);
});

void test("an interrupted install is never published and a retry recovers", async () => {
  const cache = fixture(),
    root = fixture();
  lockedWorkspace(root);
  const args = options(root, cache);
  await expect(
    ensureDependencies({
      ...args,
      runCommand: async (command, runOptions) => {
        await fakeInstall(command, runOptions);
        throw new Error("interrupted");
      },
    }),
  ).rejects.toThrow(/interrupted/);
  assert.equal(fs.existsSync(path.join(root, "node_modules")), false);
  const diagnostics: string[] = [];
  const result = await ensureDependencies({ ...args, log: (message) => diagnostics.push(message) });
  assert.equal(result.cacheState, "rebuilt");
  assert.ok(diagnostics[0].includes("Recovering"));
});

void test.each(["ready", "input", "package"] as const)(
  "rebuilds corrupt %s without breaking an existing environment link",
  async (corruption) => {
    const cache = fixture(),
      first = fixture(),
      next = fixture();
    lockedWorkspace(first);
    lockedWorkspace(next);
    const previous = await ensureDependencies(options(first, cache));
    const oldPath = fs.realpathSync(path.join(first, "node_modules"));
    const ready = path.join(cache, "v1", "environments", previous.fingerprint, "ready.json");
    if (corruption === "ready") fs.writeFileSync(ready, "{broken");
    else if (corruption === "input")
      fs.writeFileSync(path.join(path.dirname(oldPath), "package.json"), "{}");
    else fs.rmSync(path.join(oldPath, "@typespec", "compiler", "package.json"));
    const result = await ensureDependencies(options(next, cache));
    assert.equal(result.cacheState, "rebuilt");
    assert.notEqual(fs.realpathSync(path.join(next, "node_modules")), oldPath);
    assert.equal(fs.realpathSync(path.join(first, "node_modules")), oldPath);
    if (corruption !== "package") preflightToolchain(first);
  },
);

void test.each(["metadata", "transitive", "internal"] as const)(
  "rebuilds changed or missing %s files without mutating the published generation",
  async (corruption) => {
    const cache = fixture(),
      first = fixture(),
      next = fixture();
    lockedWorkspace(first);
    lockedWorkspace(next);
    const initial = await ensureDependencies(options(first, cache));
    const environment = fs.realpathSync(path.join(first, "node_modules"));
    if (corruption === "metadata") {
      fs.writeFileSync(path.join(environment, ".modules.yaml"), "layoutVersion: 4\n");
    } else if (corruption === "transitive") {
      fs.rmSync(path.join(environment, "transitive-package"), { recursive: true });
    } else {
      fs.rmSync(path.join(environment, "transitive-package", "index.js"));
    }
    const commands: string[][] = [];
    const result = await ensureDependencies({
      ...options(next, cache),
      runCommand: (command, args) => {
        commands.push(command.args);
        return fakeInstall(command, args);
      },
    });
    assert.equal(result.fingerprint, initial.fingerprint);
    assert.equal(result.cacheState, "rebuilt");
    assert.equal(result.reused, false);
    assert.notEqual(fs.realpathSync(path.join(next, "node_modules")), environment);
    assert.equal(commands.length, 1);
    assert.equal(commands[0].includes("--offline"), false);
    if (corruption === "metadata") {
      assert.equal(
        fs.readFileSync(path.join(environment, ".modules.yaml"), "utf8"),
        "layoutVersion: 4\n",
      );
    } else if (corruption === "transitive") {
      assert.equal(fs.existsSync(path.join(environment, "transitive-package")), false);
    } else {
      assert.equal(fs.existsSync(path.join(environment, "transitive-package", "index.js")), false);
    }
    const rebuilt = fs.realpathSync(path.join(next, "node_modules"));
    assert.equal(fs.existsSync(path.join(rebuilt, "transitive-package", "package.json")), true);
    assert.equal(fs.existsSync(path.join(rebuilt, "transitive-package", "index.js")), true);
  },
);

void test("rebuilds a retargeted dependency link without mutating the published generation", async () => {
  const cache = fixture(),
    first = fixture(),
    next = fixture();
  lockedWorkspace(first);
  lockedWorkspace(next);
  const runInstallWithLink: typeof fakeInstall = async (command, args) => {
    await fakeInstall(command, args);
    const modules = path.join(args.cwd, "node_modules");
    const alternate = path.join(modules, "alternate-package");
    write(
      alternate,
      "package.json",
      JSON.stringify({ name: "alternate-package", version: "1.0.0" }),
    );
    const link = path.join(modules, "dependency-link");
    fs.symlinkSync(
      path.join(modules, "transitive-package"),
      link,
      process.platform === "win32" ? "junction" : "dir",
    );
  };
  await ensureDependencies({ ...options(first, cache), runCommand: runInstallWithLink });
  const published = fs.realpathSync(path.join(first, "node_modules"));
  const link = path.join(published, "dependency-link");
  fs.unlinkSync(link);
  fs.symlinkSync(
    path.join(published, "alternate-package"),
    link,
    process.platform === "win32" ? "junction" : "dir",
  );
  const result = await ensureDependencies({
    ...options(next, cache),
    runCommand: runInstallWithLink,
  });
  assert.equal(result.cacheState, "rebuilt");
  assert.equal(
    fs.realpathSync(path.join(published, "dependency-link")),
    path.join(published, "alternate-package"),
  );
  const rebuilt = fs.realpathSync(path.join(next, "node_modules"));
  assert.notEqual(rebuilt, published);
  assert.equal(
    fs.realpathSync(path.join(rebuilt, "dependency-link")),
    path.join(rebuilt, "transitive-package"),
  );
});

void test("fingerprints and stages transitive local dependency code, not just package manifests", async () => {
  const root = fixture(),
    cache = fixture();
  lockedWorkspace(root);
  const manifest = readJsonObject(path.join(root, "package.json"));
  manifest.dependencies = { local: "workspace:*" };
  write(root, "package.json", JSON.stringify(manifest));
  write(root, "pnpm-workspace.yaml", "packages:\n  - libs/*\n");
  write(
    root,
    "libs/local/package.json",
    JSON.stringify({ name: "local", dependencies: { child: "file:../child" } }),
  );
  write(root, "libs/child/package.json", JSON.stringify({ name: "child" }));
  write(root, "libs/child/index.js", "export const version = 1;");
  const before = dependencyFingerprint(root);
  write(root, "libs/child/index.js", "export const version = 2;");
  assert.notEqual(dependencyFingerprint(root), before);
  await ensureDependencies(options(root, cache));
  const environment = path.dirname(fs.realpathSync(path.join(root, "node_modules")));
  assert.equal(
    fs.readFileSync(path.join(environment, "libs/child/index.js"), "utf8"),
    "export const version = 2;",
  );
});

void test.each([
  ["bar", "workspace:foo@*", "foo"],
  ["bar", "workspace:foo@^", "foo"],
  ["bar", "workspace:foo@~1.0.0", "foo"],
  ["alias", "workspace:@scope/foo@*", "@scope/foo"],
] as const)(
  "fingerprints aliased workspace dependency %s -> %s",
  (dependencyName, specifier, packageName) => {
    const root = fixture();
    lockedWorkspace(root);
    const manifest = readJsonObject(path.join(root, "package.json"));
    manifest.dependencies = { [dependencyName]: specifier };
    write(root, "package.json", JSON.stringify(manifest));
    write(root, "pnpm-workspace.yaml", "packages:\n  - libs/*\n");
    const directory = packageName.startsWith("@scope/") ? "libs/scoped" : "libs/foo";
    write(root, path.join(directory, "package.json"), JSON.stringify({ name: packageName }));
    write(root, path.join(directory, "index.js"), "export const version = 1;\n");
    const before = dependencyFingerprint(root);
    write(root, path.join(directory, "index.js"), "export const version = 2;\n");
    assert.notEqual(dependencyFingerprint(root), before);
  },
);

void test("missing local packages fail explicitly instead of deleting dependency declarations", async () => {
  const root = fixture();
  lockedWorkspace(root, true);
  const manifest = readJsonObject(path.join(root, "package.json"));
  manifest.dependencies = { local: "file:.github/shared" };
  write(root, "package.json", JSON.stringify(manifest));
  await expect(ensureDependencies(options(root, fixture()))).rejects.toThrow(
    /missing package.json/,
  );
});

void test("recovers a lock owned by an exited process but times out on a live owner", async () => {
  const root = fixture(),
    lock = path.join(root, "install.lock");
  const child = spawnSync(process.execPath, ["-e", "process.stdout.write(String(process.pid))"], {
    encoding: "utf8",
  });
  write(
    root,
    "install.lock",
    JSON.stringify({ pid: Number(String(child.stdout)), hostname: os.hostname(), token: "old" }),
  );
  const diagnostics: string[] = [];
  assert.equal(
    await withDependencyLock(lock, () => 42, { log: (message) => diagnostics.push(message) }),
    42,
  );
  assert.ok(diagnostics[0].includes("exited process"));
  write(
    root,
    "install.lock",
    JSON.stringify({ pid: process.pid, hostname: os.hostname(), token: "live" }),
  );
  await expect(
    withDependencyLock(lock, () => assert.fail("must not acquire"), { timeoutMs: 0 }),
  ).rejects.toThrow(/Timed out/);
});

void test("runs the Windows npx bootstrap without a shell", () => {
  const root = fixture();
  const npmBin = path.join(root, "node_modules", "npm", "bin");
  write(root, "npx.cmd", "@echo off\n");
  write(root, path.join("node_modules", "npm", "bin", "npx-cli.js"), "");
  const command = dependencyProcessCommand(
    { executable: "npx.cmd", args: ["--yes", "pnpm@11.8.0", "--version"] },
    { platform: "win32", env: { PATH: root }, execPath: "node.exe" },
  );
  assert.deepEqual(command, {
    executable: "node.exe",
    args: [path.join(npmBin, "npx-cli.js"), "--yes", "pnpm@11.8.0", "--version"],
  });
});

void test.each(["linux", "darwin", "win32"] as const)(
  "builds pinned pnpm commands for %s",
  (platform) => {
    assert.deepEqual(pnpmCommand("11.8.0", ["install"], platform), {
      executable: platform === "win32" ? "npx.cmd" : "npx",
      args: ["--yes", "pnpm@11.8.0", "install"],
    });
  },
);

void test("preflights required pnpm packages against the root importer", () => {
  const root = fixture();
  write(root, "package.json", packageManifest("pnpm@11.8.0"));
  const dependencies = Object.fromEntries(
    REQUIRED_TOOLCHAIN_PACKAGES.map((name, index) => [
      name,
      { specifier: "catalog:", version: `1.${index}.0(peer@1.0.0)` },
    ]),
  );
  write(
    root,
    "pnpm-lock.yaml",
    `lockfileVersion: '9.0'\nimporters:\n  .:\n    devDependencies:\n${Object.entries(dependencies)
      .map(
        ([name, value]) =>
          `      '${name}':\n        specifier: '${value.specifier}'\n        version: ${value.version}`,
      )
      .join("\n")}\n`,
  );
  for (const [index, packageName] of REQUIRED_TOOLCHAIN_PACKAGES.entries()) {
    write(
      root,
      path.join("node_modules", ...packageName.split("/"), "package.json"),
      JSON.stringify({ name: packageName, version: `1.${index}.0` }),
    );
  }
  const result = preflightToolchain(root);
  assert.equal(result.manager, "pnpm");
  assert.equal(result.packages["@typespec/compiler"], "1.0.0");
});

void test("preflights a multi-document pnpm lockfile", () => {
  const root = fixture();
  write(root, "package.json", packageManifest("pnpm@11.8.0"));
  const dependencies = Object.fromEntries(
    REQUIRED_TOOLCHAIN_PACKAGES.map((name, index) => [
      name,
      { specifier: "catalog:", version: `2.${index}.0` },
    ]),
  );
  write(
    root,
    "pnpm-lock.yaml",
    `lockfileVersion: '9.0'\nimporters:\n  .: {}\n---\nlockfileVersion: '9.0'\nimporters:\n  .:\n    devDependencies:\n${Object.entries(
      dependencies,
    )
      .map(
        ([name, value]) =>
          `      '${name}':\n        specifier: '${value.specifier}'\n        version: ${value.version}`,
      )
      .join("\n")}\n`,
  );
  for (const [index, packageName] of REQUIRED_TOOLCHAIN_PACKAGES.entries()) {
    write(
      root,
      path.join("node_modules", ...packageName.split("/"), "package.json"),
      JSON.stringify({ name: packageName, version: `2.${index}.0` }),
    );
  }
  assert.equal(preflightToolchain(root).packages["@typespec/compiler"], "2.0.0");
});
