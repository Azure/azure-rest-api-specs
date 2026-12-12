import { execPnpmExec } from "@azure-tools/specs-shared/exec";
import { debugLogger } from "@azure-tools/specs-shared/logger";

import { join } from "node:path";
import { test } from "vitest";

const repoRoot = join(import.meta.dirname, "..", "..", "..", "..");

const options = { cwd: repoRoot, logger: debugLogger };

test("Usage", async ({ expect }) => {
  await expect(execPnpmExec(["tsp-client"], options)).rejects.toThrow("Usage");
});
