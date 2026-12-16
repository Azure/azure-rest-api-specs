import crypto from "node:crypto";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { isRecord } from "./cli.ts";

function isDead(pid: number): boolean {
  try {
    process.kill(pid, 0);
    return false;
  } catch (error) {
    if (isRecord(error) && error.code === "ESRCH") return true;
    if (isRecord(error) && error.code === "EPERM") return false;
    throw error;
  }
}

export async function withDependencyLock<T>(
  file: string,
  action: () => T | Promise<T>,
  {
    timeoutMs = 5 * 60 * 1000,
    log = console.error,
    wait = (milliseconds: number): Promise<void> =>
      new Promise((resolve) => setTimeout(resolve, milliseconds)),
  }: {
    timeoutMs?: number;
    log?: (message: string) => void;
    wait?: (milliseconds: number) => Promise<void>;
  } = {},
): Promise<T> {
  fs.mkdirSync(path.dirname(file), { recursive: true });
  const started = Date.now();
  const owner = JSON.stringify({
    pid: process.pid,
    hostname: os.hostname(),
    token: crypto.randomUUID(),
  });
  const candidate = `${file}.${process.pid}.${crypto.randomUUID()}.owner`;
  fs.writeFileSync(candidate, owner, { flag: "wx", mode: 0o600 });
  try {
    while (true) {
      try {
        // Publish the fully written owner atomically; a crash cannot leave an empty lock.
        fs.linkSync(candidate, file);
        break;
      } catch (error) {
        if (!isRecord(error) || error.code !== "EEXIST") throw error;
        let previous: string;
        try {
          previous = fs.readFileSync(file, "utf8");
        } catch (readError) {
          if (isRecord(readError) && readError.code === "ENOENT") continue;
          throw readError;
        }
        let holder: unknown;
        try {
          holder = JSON.parse(previous) as unknown;
        } catch {
          holder = undefined;
        }
        if (
          isRecord(holder) &&
          holder.hostname === os.hostname() &&
          typeof holder.pid === "number" &&
          Number.isSafeInteger(holder.pid) &&
          holder.pid > 0 &&
          isDead(holder.pid)
        ) {
          const pid = holder.pid;
          await withDependencyLock(
            `${file}.recovery`,
            () => {
              let current: string;
              try {
                current = fs.readFileSync(file, "utf8");
              } catch (readError) {
                if (isRecord(readError) && readError.code === "ENOENT") return;
                throw readError;
              }
              if (current === previous) {
                log(`Recovering dependency installation lock from exited process ${pid}: ${file}`);
                fs.unlinkSync(file);
              }
            },
            { timeoutMs: Math.max(0, timeoutMs - (Date.now() - started)), log, wait },
          );
          continue;
        }
        if (Date.now() - started >= timeoutMs) {
          throw new Error(
            `Timed out waiting for dependency installation lock ${file}. Check its owner before removing a stale lock.`,
            { cause: error },
          );
        }
        await wait(100);
      }
    }
    try {
      return await action();
    } finally {
      releaseLock(file, owner);
    }
  } finally {
    fs.unlinkSync(candidate);
  }
}

function releaseLock(file: string, owner: string) {
  if (fs.readFileSync(file, "utf8") !== owner) {
    throw new Error(`Dependency installation lock ownership changed: ${file}`);
  }
  fs.unlinkSync(file);
}
