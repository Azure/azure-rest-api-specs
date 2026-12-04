import { defaultLogger } from "@azure-tools/specs-shared/logger";
import { mkdir, mkdtemp, rm, writeFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join, resolve } from "pathe";
import { afterEach, beforeEach, expect, it, vi } from "vitest";
import { runRules } from "../src/index.ts";
import { type Rule } from "../src/rule.ts";
import {
  SdkTspConfigValidationRule,
  TspConfigCommonAzServiceDirMatchPatternSubRule,
} from "../src/rules/sdk-tspconfig-validation.ts";
import { getSuppressions } from "../src/utils.ts";

let root: string;
let first: string;
let second: string;

beforeEach(async () => {
  root = resolve(await mkdtemp(join(tmpdir(), "tsv-suppression-audit-")));
  first = join(root, "first");
  second = join(root, "second");
  for (const project of [first, second]) {
    await mkdir(project);
    await writeFile(join(project, "tspconfig.yaml"), "");
  }
  vi.spyOn(console, "log").mockImplementation(() => {});
  vi.spyOn(console, "error").mockImplementation(() => {});
  vi.spyOn(console, "warn").mockImplementation(() => {});
});

afterEach(async () => {
  vi.restoreAllMocks();
  await rm(root, { recursive: true, force: true });
});

it.each(['["*"]', "[first, second]"])(
  "skips shared suppression audits for paths: %s",
  async (paths) => {
    await writeFile(
      join(root, "suppressions.yaml"),
      `- tool: TypeSpecValidation
  paths: ${paths}
  rules: [Example]
  reason: Shared legacy rule
`,
    );
    const execute = vi.fn().mockResolvedValue({ success: true });
    const rule: Rule = {
      name: "Example",
      description: "Fixture",
      suppressable: true,
      execute,
    };
    const result = await runRules(
      [rule],
      first,
      await getSuppressions(first, { includeSource: true }),
      defaultLogger,
      { fix: true, checkUnusedSuppressions: true },
    );
    expect(result.success).toBe(true);
    expect(execute).not.toHaveBeenCalled();
    expect(console.error).not.toHaveBeenCalled();
    expect(console.warn).toHaveBeenCalledWith(
      expect.stringContaining(
        "suppressions.yaml:1:3 - warning tsv/suppression-audit-skipped-shared:",
      ),
    );
    expect(console.warn).toHaveBeenCalledWith(
      expect.stringContaining("Split it into project-specific entries to audit it."),
    );
  },
);

it("skips auditing a shared SDK wildcard suppression without evaluating its validators", async () => {
  await writeFile(
    join(root, "suppressions.yaml"),
    `- tool: TypeSpecValidation
  paths: ["*/tspconfig.yaml"]
  rules: [SdkTspConfigValidation]
  sub-rules: ["parameters.*"]
  reason: Shared legacy configuration
`,
  );
  const validConfig = "parameters:\n  service-dir:\n    default: sdk/example\n";
  await writeFile(join(first, "tspconfig.yaml"), validConfig);
  const subRule = new TspConfigCommonAzServiceDirMatchPatternSubRule();
  const execute = vi.spyOn(subRule, "execute");
  const rule = new SdkTspConfigValidationRule([subRule], []);
  const run = () => rule.execute(first, defaultLogger, { checkUnusedSuppressions: true });
  const expected = {
    success: true,
    diagnostics: [
      expect.objectContaining({
        code: "suppression-audit-skipped-shared",
        path: join(root, "suppressions.yaml"),
        location: { line: 1, column: 3 },
      }),
    ],
  };
  expect(await run()).toMatchObject(expected);
  await writeFile(join(second, "tspconfig.yaml"), validConfig);
  expect(await run()).toMatchObject(expected);
  await writeFile(join(second, "tspconfig.yaml"), "parameters: [");
  expect(await run()).toMatchObject(expected);
  expect(execute).not.toHaveBeenCalled();
});
