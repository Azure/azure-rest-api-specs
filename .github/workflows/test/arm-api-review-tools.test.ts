import { mkdtemp, readFile, rm, writeFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { prepareArmReviewTools, restrictArmReviewEvents } from "../src/arm-api-review-tools.ts";

function createTools() {
  return [
    { name: "add_comment", inputSchema: { properties: { body: { type: "string" } } } },
    {
      name: "submit_pull_request_review",
      description: "Submit the buffered review",
      inputSchema: {
        type: "object",
        required: ["body"],
        additionalProperties: false,
        properties: {
          body: { type: "string", maxLength: 65_536 },
          event: { type: "string", enum: ["APPROVE", "REQUEST_CHANGES", "COMMENT"] },
          pull_request_number: { type: "number" },
        },
      },
    },
  ] as const;
}

describe("ARM review tool event restriction", () => {
  it("exposes only COMMENT without changing other tools, fields, or the source", () => {
    const source = createTools();
    const original = structuredClone(source);
    const result = restrictArmReviewEvents(source);
    const expected = createTools();
    Object.assign(expected[1].inputSchema.properties.event, {
      enum: ["COMMENT"],
      default: "COMMENT",
    });
    expect(result).toEqual(expected);
    expect(source).toEqual(original);
  });

  it("is idempotent", () => {
    const first = restrictArmReviewEvents(createTools());
    expect(restrictArmReviewEvents(first)).toEqual(first);
  });

  it.each([null, {}, "tools", [], [{ name: "add_comment" }]])(
    "rejects a missing submission tool: %j",
    (source) => {
      expect(() => restrictArmReviewEvents(source)).toThrow();
    },
  );

  it("rejects duplicate submission tools", () => {
    const source = createTools();
    expect(() => restrictArmReviewEvents([...source, source[1]])).toThrow("exactly one");
  });

  it.each([
    {},
    { inputSchema: {} },
    { inputSchema: { properties: { event: null } } },
    { inputSchema: { properties: { event: { type: "number", enum: ["COMMENT"] } } } },
    { inputSchema: { properties: { event: { type: "string", enum: ["APPROVE"] } } } },
    { inputSchema: { properties: { event: { type: "string", enum: ["COMMENT", 1] } } } },
  ])("rejects an unsupported event schema: %j", (schema) => {
    expect(() =>
      restrictArmReviewEvents([{ name: "submit_pull_request_review", ...schema }]),
    ).toThrow("unsupported event schema");
  });

  it("writes a separate narrowed source and preserves the original bytes", async () => {
    const directory = await mkdtemp(join(tmpdir(), "arm-review-tools-"));
    try {
      const sourcePath = join(directory, "source.json");
      const outputPath = join(directory, "restricted.json");
      const original = JSON.stringify(createTools());
      await writeFile(sourcePath, original);
      await prepareArmReviewTools(sourcePath, outputPath);
      expect(JSON.parse(await readFile(outputPath, "utf8"))).toEqual(
        restrictArmReviewEvents(createTools()),
      );
      expect(await readFile(sourcePath, "utf8")).toBe(original);
      await expect(prepareArmReviewTools(sourcePath, sourcePath)).rejects.toThrow(
        "must not overwrite",
      );
      await writeFile(sourcePath, "{}");
      await expect(prepareArmReviewTools(sourcePath, outputPath)).rejects.toThrow();
    } finally {
      await rm(directory, { recursive: true, force: true });
    }
  });
});
