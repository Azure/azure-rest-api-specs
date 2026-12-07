import { expect, it } from "vitest";
import {
  classifySuppression,
  clientCustomizationChanges,
  sdkLanguage,
} from "../src/classify-sdk-resolutions.ts";

it.each([
  ["Deleted or renamed enum value `Status.READY`", "enum value removal or rename"],
  ["`StatusReady` from enum `Status` has been removed", "enum value removal or rename"],
  [
    "Model `Widget` deleted or renamed its instance variable `properties`",
    "member removal or rename",
  ],
  ["Field `Name` of struct `Widget` has been removed", "member removal or rename"],
  ["Deleted or renamed model `Widget`", "model removal or rename"],
  ["Struct `Widget` has been removed", "model removal or rename"],
  ["Enum `Status` has been removed", "enum removal or rename"],
  ["Function `Client.Get` has been removed", "operation removal or rename"],
  ["Operation Widgets.get has a new signature", "operation signature change"],
  [
    "The class 'Widget' method '__init__' had its parameter 'size' default value changed",
    "parameter default change",
  ],
  ["Unrecognized tool output", "unknown"],
])("classifies suppression %s", (message, kind) => {
  expect(classifySuppression(message)).toBe(kind);
});

it("maps SDK repositories to language names", () => {
  expect(sdkLanguage("azure-sdk-for-js")).toBe("JavaScript");
  expect(sdkLanguage("azure-sdk-for-net")).toBe(".NET");
  expect(sdkLanguage("azure-sdk-for-python")).toBe("Python");
});

it("records exact multiline code and ignores comments and formatting-only changes", () => {
  const before = '@@clientName(Widget, "Name with spaces", "go");';
  const unchanged =
    '// @@clientName(Other, "Fake", "python");\n@@clientName(\n  Widget,\n  "Name with spaces",\n  "go",\n);';
  expect(clientCustomizationChanges("client.tsp", before, unchanged)).toEqual([]);
  const code = '@@clientName(\n  Widget,\n  "LegacyWidget",\n  "go"\n);';
  expect(clientCustomizationChanges("client.tsp", before, code)).toEqual([
    {
      path: "client.tsp",
      action: "mitigate",
      verification: "inferred",
      kind: "SDK name change",
      target: "Widget",
      languages: ["Go"],
      scope: "go",
      changeType: "modified",
      beforeCode: before,
      code,
    },
  ]);
});

it("classifies language-scoped flattening, signatures and visibility, without using name strings as scopes", () => {
  const changes = clientCustomizationChanges(
    "client.tsp",
    "",
    [
      '@@flattenProperty(Widget.properties, "python");',
      '@@override(Widgets.get, LegacyGet, "java,go");',
      '@@access(Widget, Access.public, #{scope: "csharp"});',
      '@@clientName(Widget, "python");',
      '@@scope(Widgets.internal, "!(python)");',
      "@@alternateType(Widget.size, int32, unknownScope);",
    ].join("\n"),
  );
  expect(changes.map(({ kind, languages }) => ({ kind, languages }))).toEqual([
    { kind: "model property flattening", languages: ["Python"] },
    { kind: "operation signature change", languages: ["Java", "Go"] },
    { kind: "SDK visibility change", languages: [".NET"] },
    { kind: "SDK name change", languages: ["All SDKs (unscoped)"] },
    { kind: "SDK member availability change", languages: ["All SDKs except Python"] },
    { kind: "SDK type change", languages: ["unknown"] },
  ]);
});

it("captures inline customizations and removed statements", () => {
  const code = '@clientName("LegacyWidget", "javascript")\nmodel Widget { name: string; }';
  const changes = clientCustomizationChanges("client.tsp", "", code);
  expect(changes[0]).toMatchObject({ languages: ["JavaScript"], code, target: "Widget" });
  const removed = clientCustomizationChanges(
    "client.tsp",
    '@@clientName(Widget, "LegacyWidget", "go");',
    "",
  );
  expect(removed[0]).toMatchObject({ changeType: "removed", languages: ["Go"], code: null });
});

it("fails explicitly for invalid TypeSpec instead of reporting no customizations", () => {
  expect(() => clientCustomizationChanges("client.tsp", "", "@@clientName(")).toThrow(
    "Cannot parse client.tsp",
  );
});

it("records override operation definitions with unknown language instead of guessing from names", () => {
  const code = "op LegacyGet(name: string): Widget;";
  expect(clientCustomizationChanges("client.tsp", "", code)[0]).toMatchObject({
    kind: "operation signature change",
    languages: ["unknown"],
    target: "LegacyGet",
    code,
  });
});

it("retains unfamiliar customizations as unknown and ignores documentation-only edits", () => {
  expect(
    clientCustomizationChanges("client.tsp", "", '@@customSdkOption(Widget, "go");')[0],
  ).toMatchObject({
    kind: "unknown client customization",
    languages: ["unknown"],
  });
  expect(
    clientCustomizationChanges(
      "client.tsp",
      "model Widget { name: string; }",
      "/** Different documentation. */\nmodel Widget { name: string; }",
    ),
  ).toEqual([]);
});

it("does not classify TypeSpec linter suppressions as SDK mitigation", () => {
  const before = '@clientName("LegacyClient", "go")\ninterface Client { op get(): Widget; }';
  const after =
    '@clientName("LegacyClient", "go")\ninterface Client { #suppress "some-linter-rule" "back compat"\nop get(): Widget; }';
  expect(clientCustomizationChanges("client.tsp", before, after)).toEqual([]);
});
