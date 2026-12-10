export type UnifiedDiffRevision = "base" | "current";

export type UnifiedDiffHunk = {
  baseStart: number;
  baseCount: number;
  currentStart: number;
  currentCount: number;
  lines: string[];
};

const HUNK_HEADER = /^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@/;

export function parseUnifiedDiffHunks(diff: string): UnifiedDiffHunk[] {
  const hunks: UnifiedDiffHunk[] = [];
  const lines = diff.split(/\r?\n/);
  for (let index = 0; index < lines.length; index += 1) {
    const match = HUNK_HEADER.exec(lines[index]);
    if (!match) {
      continue;
    }

    const baseCount = Number(match[2] ?? 1);
    const currentCount = Number(match[4] ?? 1);
    let remainingBaseLines = baseCount;
    let remainingCurrentLines = currentCount;
    const hunkLines: string[] = [];

    for (
      index += 1;
      index < lines.length && (remainingBaseLines > 0 || remainingCurrentLines > 0);
      index += 1
    ) {
      const line = lines[index];
      hunkLines.push(line);
      if (line.startsWith("\\")) {
        continue;
      }
      if (line.startsWith("+")) {
        remainingCurrentLines -= 1;
      } else if (line.startsWith("-")) {
        remainingBaseLines -= 1;
      } else {
        remainingBaseLines -= 1;
        remainingCurrentLines -= 1;
      }
    }
    index -= 1;

    hunks.push({
      baseStart: Number(match[1]),
      baseCount,
      currentStart: Number(match[3]),
      currentCount,
      lines: hunkLines,
    });
  }
  return hunks;
}

export function getChangedLineNumbers(
  hunk: Pick<UnifiedDiffHunk, "baseStart" | "currentStart" | "lines">,
  revision: UnifiedDiffRevision,
): number[] {
  let baseLine = hunk.baseStart;
  let currentLine = hunk.currentStart;
  const changedLines: number[] = [];

  for (const line of hunk.lines) {
    if (line.startsWith("\\")) {
      continue;
    }
    if (line.startsWith("+")) {
      if (revision === "current") {
        changedLines.push(currentLine);
      }
      currentLine += 1;
    } else if (line.startsWith("-")) {
      if (revision === "base") {
        changedLines.push(baseLine);
      }
      baseLine += 1;
    } else {
      baseLine += 1;
      currentLine += 1;
    }
  }
  return changedLines;
}

export function getChangedLinesFromUnifiedDiff(
  diff: string,
  revision: UnifiedDiffRevision,
): Set<number> {
  return new Set(
    parseUnifiedDiffHunks(diff).flatMap((hunk) => getChangedLineNumbers(hunk, revision)),
  );
}
