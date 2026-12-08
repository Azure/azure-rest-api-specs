import fs from "node:fs";
import path from "node:path";
import { expect, test } from "vitest";

void test("overlays shared source-index dependencies from SkillBranch", () => {
  const pipeline = fs.readFileSync(
    path.join(import.meta.dirname, "../evals/pipeline/typespec-assessment-preeval.yml"),
    "utf8",
  );

  expect(pipeline).toContain(".github/shared/src/unified-diff.ts");
});
