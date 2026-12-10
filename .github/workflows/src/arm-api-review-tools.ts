import { readFile, writeFile } from "node:fs/promises";
import { resolve } from "node:path";

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

export function restrictArmReviewEvents(source: unknown): unknown[] {
  if (!Array.isArray(source)) {
    throw new Error("ARM review tools must be an array");
  }
  const tools: unknown[] = structuredClone(source);
  const reviewTools = tools.filter(
    (tool): tool is Record<string, unknown> =>
      isRecord(tool) && tool.name === "submit_pull_request_review",
  );
  if (reviewTools.length !== 1) {
    throw new Error("Expected exactly one ARM review submission tool");
  }
  const schema = reviewTools[0].inputSchema;
  const properties = isRecord(schema) ? schema.properties : undefined;
  const event = isRecord(properties) ? properties.event : undefined;
  if (
    !isRecord(event) ||
    event.type !== "string" ||
    !Array.isArray(event.enum) ||
    !event.enum.every((value: unknown) => typeof value === "string") ||
    !event.enum.includes("COMMENT")
  ) {
    throw new Error("ARM review submission tool has an unsupported event schema");
  }
  event.enum = ["COMMENT"];
  event.default = "COMMENT";
  return tools;
}

export async function prepareArmReviewTools(sourcePath: string, outputPath: string) {
  if (resolve(sourcePath) === resolve(outputPath)) {
    throw new Error("ARM review tools must not overwrite the upstream source");
  }
  const source = JSON.parse(await readFile(sourcePath, "utf8")) as unknown;
  const tools = restrictArmReviewEvents(source);
  await writeFile(outputPath, JSON.stringify(tools, null, 2));
}
