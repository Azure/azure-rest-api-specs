import { basename, resolve, sep } from "node:path";
import { describe, expect, it } from "vitest";
import {
  getLastFourPathSegments,
  includesSegment,
  untilLastSegment,
  untilLastSegmentWithParent,
} from "../src/path.ts";

describe("path", () => {
  it("returns the trailing four forward-slash-separated segments", () => {
    expect(
      getLastFourPathSegments(
        "/specification/service/resource-manager/provider/stable/2025-01-01/service.json",
      ),
    ).toEqual("provider/stable/2025-01-01/service.json");
  });

  it.each([
    ["/a/b/c/d.txt", "d.txt", true],
    ["/a/b/c/d.txt", "c", true],
    ["/a/b/c/d.txt", "b", true],
    ["/a/b/c/d.txt", "a", true],
    ["/a/b/c/d.txt", "", true],
    ["/a/b/c/d.txt", "z", false],
    ["/a/b/c/d.txt", sep, false],
    // Ensure path is resolved (against cwd) before searching
    ["a/b/c/d.txt", "d.txt", true],
    ["a/b/c/d.txt", "c", true],
    ["a/b/c/d.txt", "b", true],
    ["a/b/c/d.txt", "a", true],
    ["a/b/c/d.txt", basename(process.cwd()), true],
    ["a/b/c/d.txt", "", true],
    ["a/b/c/d.txt", sep, false],
    // Multiple occurrences of segment
    ["/a/b/a/c/a/d.txt", "a", true],
  ])("includesSegment(%o, %o) => %o", (path, segment, expected) => {
    expect(includesSegment(path, segment)).toEqual(expected);
  });

  it.each([
    ["/a/b/c/d.txt", "d.txt", "/a/b/c/d.txt"],
    ["/a/b/c/d.txt", "c", "/a/b/c"],
    ["/a/b/c/d.txt", "b", "/a/b"],
    ["/a/b/c/d.txt", "a", "/a"],
    ["/a/b/c/d.txt", "", "/"],
    ["/a/b/c/d.txt", "z", ""],
    ["/a/b/c/d.txt", sep, ""],
    // Ensure path is resolved (against cwd) before searching
    ["a/b/c/d.txt", "d.txt", "a/b/c/d.txt"],
    ["a/b/c/d.txt", "c", "a/b/c"],
    ["a/b/c/d.txt", "b", "a/b"],
    ["a/b/c/d.txt", "a", "a"],
    // Cannot easily test segment "" with relative path, since result is subset of cwd. Covered in absolute path test.
    // ["a/b/c/d.txt", "", "/"],
    ["a/b/c/d.txt", sep, ""],
    // Ensure last occurrence of segment is used
    ["/a/b/a/c/a/d.txt", "a", "/a/b/a/c/a"],
  ])("untilLastSegment(%o, %o) => %o", (path, segment, expected) => {
    const resolvedExpected = expected === "" ? "" : resolve(expected);
    expect(untilLastSegment(path, segment)).toEqual(resolvedExpected);
  });

  it.each([
    ["/a/b/c/d.txt", "d.txt", ""],
    ["/a/b/c/d.txt", "c", "/a/b/c/d.txt"],
    ["/a/b/c/d.txt", "b", "/a/b/c"],
    ["/a/b/c/d.txt", "a", "/a/b"],
    ["/a/b/c/d.txt", "", "/a"],
    ["/a/b/c/d.txt", "z", ""],
    ["/a/b/c/d.txt", sep, ""],
    // Ensure path is resolved (against cwd) before searching
    ["a/b/c/d.txt", "d.txt", ""],
    ["a/b/c/d.txt", "c", "a/b/c/d.txt"],
    ["a/b/c/d.txt", "b", "a/b/c"],
    ["a/b/c/d.txt", "a", "a/b"],
    // Cannot easily test segment "" with relative path, since result is subset of cwd. Covered in absolute path test.
    // ["a/b/c/d.txt", "", "/home"],
    ["a/b/c/d.txt", sep, ""],
    // Ensure last occurrence of segment is used
    ["/a/b/a/c/a/d.txt", "a", "/a/b/a/c/a/d.txt"],
  ])("untilLastSegmentWithParent(%o, %o) => %o", (path, segment, expected) => {
    const resolvedExpected = expected === "" ? "" : resolve(expected);
    expect(untilLastSegmentWithParent(path, segment)).toEqual(resolvedExpected);
  });
});
