import type { Model, Program, RuleRef } from "@typespec/compiler";
import { getSourceLocation } from "@typespec/compiler";
import { describe, expect, it } from "vitest";
import { getOpenAIExclusiveTargetFilter } from "../src/rules/openai-exclusive.ts";
import { compileProgram, lintWithRuleSet, type LintResult } from "./tester.ts";

const azureCore: RuleRef[] = ["@azure-tools/typespec-azure-core/all"];

function targets(results: LintResult[], rule: string): (string | undefined)[] {
  return results.filter((result) => result.rule === rule).map((result) => result.target);
}

describe("OpenAI-aware upstream rule wrappers", () => {
  it("reports enum findings for Foundry models but skips OpenAI-only models", async () => {
    const results = await lintWithRuleSet(
      `
      enum FoundryState { active }
      enum OpenAIState { active }
      enum SharedState { active }
      @route("/widgets") @get op getWidget(): FoundryState;
      @route("/widgets/shared") @get op getSharedWidget(): SharedState;
      @route("/openai/v1/models") @get op getModel(): OpenAIState;
      @route("/openai/v1/shared") @get op getSharedModel(): SharedState;
      `,
      "data-plane",
      azureCore,
    );

    expect(targets(results, "no-enum")).toEqual(["FoundryState", "SharedState"]);
  });

  it("filters operation findings for OpenAI routes", async () => {
    const results = await lintWithRuleSet(
      `
      using Versioning;

      @service
      @versioned(Versions)
      namespace Azure.Foundry {
        enum Versions { v1: "2025-01-01" }

        @route("/widgets") @get op getWidget(): { @statusCode _: 200 };
        @route("/openai/v1/models") @get op getModel(): { @statusCode _: 200 };
      }
      `,
      "data-plane",
      azureCore,
      ["@typespec/versioning"],
    );

    expect(
      results
        .filter(
          (result) =>
            result.rule === "operation-missing-api-version" || result.rule === "no-response-body",
        )
        .map((result) => [result.rule, result.target])
        .sort(),
    ).toEqual([
      ["no-response-body", "getWidget"],
      ["operation-missing-api-version", "getWidget"],
    ]);
  });

  it("wraps client generator findings for OpenAI-only models", async () => {
    const results = await lintWithRuleSet(
      `
      model FoundryWidget { FoundryWidget: string; }
      model OpenAIWidget { OpenAIWidget: string; }
      @route("/widgets") @get op getWidget(): FoundryWidget;
      @route("/openai/v1/models") @get op getModel(): OpenAIWidget;
      `,
      "data-plane",
      [...azureCore, "@azure-tools/typespec-client-generator-core/best-practices:csharp"],
    );

    expect(targets(results, "property-name-conflict")).toEqual(["FoundryWidget"]);
  });

  it("follows references to enum members to their enum", async () => {
    const results = await lintWithRuleSet(
      `
      enum OpenAIState { active, inactive }
      enum SharedState { active, inactive }
      model FoundryWidget { state: SharedState.active; }
      model OpenAIWidget { state: OpenAIState.active; other: SharedState.inactive; }
      @route("/widgets") @get op getWidget(): FoundryWidget;
      @route("/openai/v1/widgets") @get op getOpenAIWidget(): OpenAIWidget;
      `,
      "data-plane",
      azureCore,
    );

    expect(targets(results, "no-enum")).toEqual(["SharedState"]);
  });

  it("follows references to union variants to their union", async () => {
    const results = await lintWithRuleSet(
      `
      union OpenAIKind { a: "a", b: "b" }
      union SharedKind { a: "a", b: "b" }
      model FoundryWidget { kind: SharedKind.a; }
      model OpenAIWidget { kind: OpenAIKind.a; other: SharedKind.b; }
      @route("/widgets") @get op getWidget(): FoundryWidget;
      @route("/openai/v1/widgets") @get op getOpenAIWidget(): OpenAIWidget;
      `,
      "data-plane",
      azureCore,
    );

    expect(targets(results, "no-closed-literal-union")).toEqual(["SharedKind"]);
  });

  it("follows property types of earlier API versions", async () => {
    const results = await lintWithRuleSet(
      `
      using Versioning;

      @service
      @versioned(Versions)
      namespace Azure.Foundry {
        enum Versions { v1: "2025-01-01", v2: "2025-02-01" }
        enum LegacyFoundryState { active }
        enum LegacyOpenAIState { active }
        model FoundryWidget { @typeChangedFrom(Versions.v2, LegacyFoundryState) state: string; }
        model OpenAIWidget { @typeChangedFrom(Versions.v2, LegacyOpenAIState) state: string; }
        @route("/widgets") @get op getWidget(): FoundryWidget;
        @route("/openai/v1/widgets") @get op getOpenAIWidget(): OpenAIWidget;
      }
      `,
      "data-plane",
      azureCore,
      ["@typespec/versioning"],
    );

    expect(targets(results, "no-enum")).toEqual(["LegacyFoundryState"]);
  });

  it("follows return types of earlier API versions", async () => {
    const results = await lintWithRuleSet(
      `
      using Versioning;

      @service
      @versioned(Versions)
      namespace Azure.Foundry {
        enum Versions { v1: "2025-01-01", v2: "2025-02-01" }
        enum LegacyFoundryState { active }
        enum LegacyOpenAIState { active }
        @returnTypeChangedFrom(Versions.v2, LegacyFoundryState)
        @route("/state") @get op getState(): string;
        @returnTypeChangedFrom(Versions.v2, LegacyOpenAIState)
        @route("/openai/v1/state") @get op getOpenAIState(): string;
      }
      `,
      "data-plane",
      azureCore,
      ["@typespec/versioning"],
    );

    expect(targets(results, "no-enum")).toEqual(["LegacyFoundryState"]);
  });

  it("skips models spread only into OpenAI-only models", async () => {
    const results = await lintWithRuleSet(
      `
      model FoundryFields { FoundryFields: string; }
      model OpenAIFields { OpenAIFields: string; }
      model FoundryWidget { ...FoundryFields; }
      model OpenAIWidget { ...OpenAIFields; }
      @route("/widgets") @get op getWidget(): FoundryWidget;
      @route("/openai/v1/widgets") @get op getOpenAIWidget(): OpenAIWidget;
      `,
      "data-plane",
      [...azureCore, "@azure-tools/typespec-client-generator-core/best-practices:csharp"],
    );

    expect(targets(results, "property-name-conflict")).toEqual(["FoundryFields"]);
  });

  it("skips a derived model used only by OpenAI routes when a sibling is used by Foundry", async () => {
    const results = await lintWithRuleSet(
      `
      /** A widget. */
      @discriminator("kind")
      model Widget { /** The kind. */ kind: string; }
      model FoundryWidget extends Widget { /** The kind. */ kind: "foundry"; }
      model OpenAIWidget extends Widget { /** The kind. */ kind: "openai"; }
      /** Gets a widget. */
      @route("/widgets") @get op getWidget(): FoundryWidget;
      /** Gets a widget. */
      @route("/openai/v1/widgets") @get op getOpenAIWidget(): OpenAIWidget;
      `,
      "data-plane",
      azureCore,
    );

    expect(targets(results, "documentation-required")).toEqual(["FoundryWidget"]);
  });
});

describe("OpenAI-exclusive target filter", () => {
  async function compileEnvelopes(): Promise<{
    program: Program;
    returnTypeOf: (name: string) => Model;
  }> {
    const program = await compileProgram(`
      model Envelope<T> { value: T; }
      model OpenAIEnvelope<T> { value: T; }
      model FoundryItem { id: string; }
      model OpenAIItem { id: string; }
      @route("/items") @get op getItem(): Envelope<FoundryItem>;
      @route("/openai/v1/items") @get op getOpenAIItem(): Envelope<OpenAIItem>;
      @route("/openai/v1/other") @get op getOtherItem(): OpenAIEnvelope<OpenAIItem>;
    `);
    const operations = program.getGlobalNamespaceType().operations;
    const returnTypeOf = (name: string) => {
      const returnType = operations.get(name)?.returnType;
      if (returnType?.kind !== "Model") throw new Error(`Expected ${name} to return a model.`);
      return returnType;
    };
    return { program, returnTypeOf };
  }

  function valueOf(model: Model) {
    const property = model.properties.get("value");
    if (property?.node === undefined) throw new Error("Expected a declared value property.");
    return { property, node: property.node };
  }

  it("classifies template instances by their own usage", async () => {
    const { program, returnTypeOf } = await compileEnvelopes();
    const isExclusive = getOpenAIExclusiveTargetFilter(program);

    expect(isExclusive(valueOf(returnTypeOf("getItem")).property)).toBe(false);
    expect(isExclusive(valueOf(returnTypeOf("getOpenAIItem")).property)).toBe(true);
    expect(isExclusive(valueOf(returnTypeOf("getOtherItem")).property)).toBe(true);
  });

  it("reports nodes and locations of a template that a Foundry instance also uses", async () => {
    const { program, returnTypeOf } = await compileEnvelopes();
    const isExclusive = getOpenAIExclusiveTargetFilter(program);
    const shared = valueOf(returnTypeOf("getOpenAIItem")).node;
    const exclusive = valueOf(returnTypeOf("getOtherItem")).node;

    expect(isExclusive(shared)).toBe(false);
    expect(isExclusive(getSourceLocation(shared))).toBe(false);
    expect(isExclusive(exclusive)).toBe(true);
    expect(isExclusive(getSourceLocation(exclusive))).toBe(true);
  });

  it("classifies template instance targets by their template mapper", async () => {
    const { program, returnTypeOf } = await compileEnvelopes();
    const isExclusive = getOpenAIExclusiveTargetFilter(program);
    const instanceTarget = (model: Model) => {
      if (model.node === undefined || model.templateMapper === undefined) {
        throw new Error("Expected a template instance.");
      }
      return { node: model.node, templateMapper: model.templateMapper };
    };

    expect(isExclusive(instanceTarget(returnTypeOf("getItem")))).toBe(false);
    expect(isExclusive(instanceTarget(returnTypeOf("getOpenAIItem")))).toBe(true);
  });
});
