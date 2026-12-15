import { describe, expect, it } from "vitest";
import { lintWithRuleSet } from "./tester.ts";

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
      ["@azure-tools/typespec-azure-core/all"],
    );

    expect(results.filter((result) => result.rule === "no-enum").map((result) => result.target)).toEqual([
      "FoundryState",
      "SharedState",
    ]);
  });

  it("filters operation findings for OpenAI routes", async () => {
    const results = await lintWithRuleSet(
      `
      import "@typespec/versioning";
      using TypeSpec.Versioning;

      @versioned(Versions)
      namespace Azure.Foundry {
        enum Versions { v1: "2025-01-01"; }

        @route("/widgets") @get op getWidget(): void;
        @route("/openai/v1/models") @get op getModel(): void;
      }
      `,
      "data-plane",
      ["@azure-tools/typespec-azure-core/all"],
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
      [
        "@azure-tools/typespec-azure-core/all",
        "@azure-tools/typespec-client-generator-core/best-practices:csharp",
      ],
    );

    expect(
      results
        .filter((result) => result.rule === "property-name-conflict")
        .map((result) => result.target),
    ).toEqual(["FoundryWidget"]);
  });
});
