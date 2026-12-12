import { join } from "node:path";
import { expect, test } from "vitest";
import {
  type Suppression,
  type SuppressionOptions,
  getSuppressions,
  getSuppressionsForTools,
} from "../src/index.ts";

/**
 * Returns the suppressions for a tool (default "TestTool") applicable to a path under folder "e2e".
 *
 * @param path Relative path to to file or directory to analyze, under folder "e2e".
 * @param tool Name of tool. Matched against property "tool" in suppressions.yaml.  Defaults to "TestTool".
 * @returns Array of suppressions matching tool and path (may be empty).
 */
async function getTestSuppressions(
  path: string,
  tool: string = "TestTool",
): Promise<Suppression[]> {
  return await getSuppressions(tool, join(__dirname, "e2e", path));
}

test.concurrent("no suppressions.yaml", async () => {
  const suppressions: Suppression[] = await getTestSuppressions("noSuppressionsYaml");
  expect(suppressions).toEqual([]);
});

test.concurrent("empty suppressions.yaml", async () => {
  const suppressions: Suppression[] = await getTestSuppressions("emptySuppressionsYaml");
  expect(suppressions).toEqual([]);
  expect(
    await getSuppressions(
      "TestTool",
      join(__dirname, "e2e", "emptySuppressionsYaml"),
      {},
      { includeSource: true },
    ),
  ).toEqual([]);
});

test.concurrent("suppress foo.json, get foo.json", async () => {
  const suppressions: Suppression[] = await getTestSuppressions(
    join("suppressFooJson", "foo.json"),
  );
  expect(suppressions).toEqual([
    {
      tool: "TestTool",
      paths: ["foo.json"],
      reason: "test",
    },
  ]);
});

test.concurrent("suppress foo.json, get bar.json", async () => {
  const suppressions: Suppression[] = await getTestSuppressions(
    join("suppressFooJson", "bar.json"),
  );
  expect(suppressions).toEqual([]);
});

test.concurrent("suppress foo.json, get foo.json w/ different tool", async () => {
  const suppressions: Suppression[] = await getTestSuppressions(
    join("suppressFooJson", "foo.json"),
    "TestToolNotExist",
  );
  expect(suppressions).toEqual([]);
});

test.concurrent("get suppressions for multiple tools", async () => {
  const suppressions = await getSuppressionsForTools(
    ["TestTool2", "TestTool", "TestTool2"],
    join(__dirname, "e2e", "suppressFooJson", "foo.json"),
  );

  expect(suppressions).toEqual([
    {
      tool: "TestTool2",
      paths: ["foo.json"],
      reason: "test 2",
    },
    {
      tool: "TestTool",
      paths: ["foo.json"],
      reason: "test",
    },
  ]);
});

test.concurrent("source locations identify entries from ancestor files", async () => {
  const fixture = join(__dirname, "e2e", "merge");
  const suppressions = await getSuppressions(
    "TestTool",
    join(fixture, "foo", "bar", "bar.json"),
    {},
    { includeSource: true },
  );

  expect(suppressions.every((suppression) => suppression.source !== undefined)).toBe(true);
  expect(
    suppressions
      .filter(({ reason }) =>
        ["bar-globstar", "foo-bar-exact", "root-foo-bar-star"].includes(reason),
      )
      .map(({ reason, source }) => ({ reason, source })),
  ).toEqual([
    {
      reason: "bar-globstar",
      source: { path: join(fixture, "foo", "bar", "suppressions.yaml"), line: 1, column: 3 },
    },
    {
      reason: "foo-bar-exact",
      source: { path: join(fixture, "foo", "suppressions.yaml"), line: 21, column: 3 },
    },
    {
      reason: "root-foo-bar-star",
      source: { path: join(fixture, "suppressions.yaml"), line: 17, column: 3 },
    },
  ]);
});

test.concurrent("multiple tools retain context and opt-in source locations", async () => {
  const fixture = join(__dirname, "e2e", "suppressFooJson");
  const options: SuppressionOptions = { includeSource: true };
  const tools = ["ConditionalTool", "TestTool", "ConditionalTool"];
  const suppressions = await getSuppressionsForTools(
    tools,
    join(fixture, "foo.json"),
    { enabled: true },
    options,
  );

  expect(suppressions.map(({ tool, source }) => ({ tool, source }))).toEqual([
    {
      tool: "ConditionalTool",
      source: { path: join(fixture, "suppressions.yaml"), line: 9, column: 3 },
    },
    {
      tool: "TestTool",
      source: { path: join(fixture, "suppressions.yaml"), line: 1, column: 3 },
    },
  ]);
  const disabled = await getSuppressionsForTools(
    tools,
    join(fixture, "foo.json"),
    { enabled: false },
    options,
  );
  expect(disabled.map(({ tool }) => tool)).toEqual(["TestTool"]);
});

test.concurrent("merge, get bar.json", async () => {
  const suppressions: Suppression[] = await getTestSuppressions(
    join("merge", "foo", "bar", "bar.json"),
  );
  expect(suppressions).toEqual([
    {
      tool: "TestTool",
      paths: ["**"],
      reason: "bar-globstar",
    },
    {
      tool: "TestTool",
      paths: ["*"],
      reason: "bar-star",
    },
    {
      tool: "TestTool",
      paths: ["bar.json"],
      reason: "bar-exact",
    },
    {
      tool: "TestTool",
      paths: ["**"],
      reason: "foo-globstar",
    },
    {
      tool: "TestTool",
      paths: ["bar/**"],
      reason: "foo-bar-globstar",
    },
    {
      tool: "TestTool",
      paths: ["bar/*"],
      reason: "foo-bar-star",
    },
    {
      tool: "TestTool",
      paths: ["bar/bar.json"],
      reason: "foo-bar-exact",
    },
    {
      tool: "TestTool",
      paths: ["foo/**"],
      reason: "root-foo-globstar",
    },
    {
      tool: "TestTool",
      paths: ["foo/bar/**"],
      reason: "root-foo-bar-globstar",
    },
    {
      tool: "TestTool",
      paths: ["foo/bar/*"],
      reason: "root-foo-bar-star",
    },
    {
      tool: "TestTool",
      paths: ["foo/bar/bar.json"],
      reason: "root-foo-bar-exact",
    },
  ]);
});

test.concurrent("merge, get foo.json", async () => {
  const suppressions: Suppression[] = await getTestSuppressions(join("merge", "foo", "foo.json"));
  expect(suppressions).toEqual([
    {
      tool: "TestTool",
      paths: ["**"],
      reason: "foo-globstar",
    },
    {
      tool: "TestTool",
      paths: ["*"],
      reason: "foo-star",
    },
    {
      tool: "TestTool",
      paths: ["foo.json"],
      reason: "foo-exact",
    },
    {
      tool: "TestTool",
      paths: ["foo/**"],
      reason: "root-foo-globstar",
    },
    {
      tool: "TestTool",
      paths: ["foo/*"],
      reason: "root-foo-star",
    },
    {
      tool: "TestTool",
      paths: ["foo/foo.json"],
      reason: "root-foo-exact",
    },
  ]);
});

test.concurrent("suppress rules", async () => {
  const suppressions: Suppression[] = await getTestSuppressions(
    join("suppressRules", "foo.json"),
    "TestTool",
  );
  expect(suppressions).toEqual([
    {
      tool: "TestTool",
      paths: ["foo.json"],
      reason: "test",
      rules: ["rule-1"],
      subRules: ["sub-rule-1"],
    },
  ]);
});
