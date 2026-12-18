import fs from "node:fs";
import path from "node:path";

type DependencyCommand = {
  executable: string;
  args: string[];
};

function resolveWindowsNpxCli(
  executable: string,
  env: NodeJS.ProcessEnv = process.env,
): string | null {
  const cliName = path.basename(executable).toLowerCase() === "npx.cmd" ? "npx-cli.js" : undefined;
  if (!cliName) return null;
  const directories = path.isAbsolute(executable)
    ? [path.dirname(executable)]
    : (env.PATH ?? "").split(path.delimiter);
  for (const directory of directories) {
    const normalized = directory.replace(/^"(.*)"$/, "$1");
    const shim = path.isAbsolute(executable) ? executable : path.join(normalized, executable);
    if (!fs.existsSync(shim)) continue;
    const cli = path.join(path.dirname(shim), "node_modules", "npm", "bin", cliName);
    if (fs.existsSync(cli)) return cli;
  }
  throw new Error(`Unable to resolve ${cliName} from ${executable}.`);
}

export function dependencyProcessCommand(
  command: DependencyCommand,
  { platform = process.platform, env = process.env, execPath = process.execPath } = {},
): DependencyCommand {
  if (platform !== "win32") return command;
  const cli = resolveWindowsNpxCli(command.executable, env);
  return cli ? { executable: execPath, args: [cli, ...command.args] } : command;
}

export function pnpmCommand(
  version: string,
  args: string[],
  platform: NodeJS.Platform = process.platform,
): DependencyCommand {
  return {
    executable: platform === "win32" ? "npx.cmd" : "npx",
    args: ["--yes", `pnpm@${version}`, ...args],
  };
}
