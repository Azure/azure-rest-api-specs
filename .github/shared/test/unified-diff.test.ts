import { describe, expect, it } from "vitest";
import { getChangedLineNumbers, parseUnifiedDiffHunks } from "../src/unified-diff.ts";

describe("unified diff", () => {
  it("treats source lines beginning with diff markers as changed content", () => {
    const [hunk] = parseUnifiedDiffHunks(`diff --git a/main.tsp b/main.tsp
--- a/main.tsp
+++ b/main.tsp
@@ -1 +1 @@
---old
+++new`);

    expect(getChangedLineNumbers(hunk, "base")).toEqual([1]);
    expect(getChangedLineNumbers(hunk, "current")).toEqual([1]);
  });
});
