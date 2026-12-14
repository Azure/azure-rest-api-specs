import { describe, expect, it } from "vitest";
import {
  getChangedLineNumbers,
  getChangedLinesFromUnifiedDiff,
  parseUnifiedDiffHunks,
} from "../src/unified-diff.ts";

describe("unified diff", () => {
  it("treats source lines beginning with diff markers as changed content", () => {
    const [hunk] = parseUnifiedDiffHunks(`diff --git a/main.tsp b/main.tsp
--- a/main.tsp
+++ b/main.tsp
@@ -1 +1 @@
---old
\\ No newline at end of file
+++new`);

    expect(getChangedLineNumbers(hunk, "base")).toEqual([1]);
    expect(getChangedLineNumbers(hunk, "current")).toEqual([1]);
  });

  it("tracks changed lines around unchanged context", () => {
    const diff = `@@ -1,2 +1,2 @@
 unchanged
-old
+new`;

    expect(getChangedLinesFromUnifiedDiff(diff, "base")).toEqual(new Set([2]));
    expect(getChangedLinesFromUnifiedDiff(diff, "current")).toEqual(new Set([2]));
  });
});
