import { describe, expect, it } from "vitest";
import { testRule, foundryTemplates, lintWithRuleSet, type LintResult } from "./tester.ts";

/**
 * The stand-in templates omit doc comments and keep the spec's closed `order` union, which the
 * wrapped Azure Core rules report. Tests of the Foundry rules ignore those findings.
 */
function withoutWrappedAzureCoreFindings(results: LintResult[]): LintResult[] {
  return results.filter(
    (result) =>
      result.rule !== "documentation-required" && result.rule !== "no-closed-literal-union",
  );
}

describe("data-plane ruleset", () => {
  it("enables the Foundry rules through the package name", async () => {
    const results = await lintWithRuleSet(
      `
      ${foundryTemplates}
      model Widget { widgetId: string; created_at: utcDateTime; }
      @route("/widgetExports/{id}/cancel") @post op cancel(@path id: string): Widget;
      `,
      "data-plane",
    );
    expect(
      withoutWrappedAzureCoreFindings(results)
        .map((result) => result.rule)
        .sort(),
    ).toEqual([
      "@azure-tools/typespec-azure-core/casing-style",
      "action-separator",
      "route-casing",
      "use-data-plane-operation",
      "use-foundry-timestamp",
    ]);
  });

  it("accepts a job resource that follows the Foundry patterns", async () => {
    const results = await lintWithRuleSet(
      `
      ${foundryTemplates}
      model WidgetExportJob is JobLike<string, string>;
      @route("/widget_export_jobs") interface WidgetExportJobs {
        create is postJob<WidgetExportJob>;
        getStatus is queryJobStatus<WidgetExportJob>;
        list is listJobs<WidgetExportJob>;
        @route("{job_id}:cancel") cancel is cancelJob<WidgetExportJob>;
        delete is deleteJob;
      }
      `,
      "data-plane",
    );
    expect(withoutWrappedAzureCoreFindings(results)).toEqual([]);
  });

  it("replaces the conflicting Azure Core settings of the rulesets that precede it", async () => {
    const results = await lintWithRuleSet(
      `
      ${foundryTemplates}
      model AzureAISearchIndex { index_name: string; indexName: string; }
      @route("/indexes") @get op getIndex is FoundryDataPlaneOperation<{}, AzureAISearchIndex>;
      `,
      "data-plane",
      ["@azure-tools/typespec-azure-core/all"],
    );
    const azureCoreRules = [
      "@azure-tools/typespec-azure-core/casing-style",
      "@azure-tools/typespec-azure-core/use-standard-operations",
    ];
    // Only the camelCase property is reported: not the model name with an acronym, the camelCase
    // job operation templates, or the operation that is not an Azure.Core signature.
    expect(
      results
        .filter((result) => azureCoreRules.includes(result.rule))
        .map((result) => [result.rule, result.target]),
    ).toEqual([["@azure-tools/typespec-azure-core/casing-style", "indexName"]]);
  });
});

describe("exceptions", () => {
  it("are suppressed with #suppress on the declaration", async () => {
    const results = await lintWithRuleSet(
      `
        #suppress "@azure-tools/typespec-foundry-core/route-casing" "External contract"
        @route("/legacyWidgets") @get op list(): void;
      `,
      "data-plane",
    );
    expect(results.some((result) => result.rule === "route-casing")).toBe(false);
  });
});

describe("Foundry Core library templates", () => {
  it("are accepted wherever the spec templates are", async () => {
    const rule = await testRule("use-job-templates");
    await rule
      .expect(`
      ${foundryTemplates}
      namespace Microsoft.Foundry.Core.StandardOperations {
        @post op PostJob<TJob extends Reflection.Model>(@body job: TJob): TJob;
        @get op QueryJobStatus<TJob extends Reflection.Model>(@path jobId: string): TJob;
      }
      model WidgetExportJob is JobLike<string, string>;
      @route("/widget_export_jobs") interface WidgetExportJobs {
        create is Microsoft.Foundry.Core.StandardOperations.PostJob<WidgetExportJob>;
        getStatus is Microsoft.Foundry.Core.StandardOperations.QueryJobStatus<WidgetExportJob>;
      }
      `)
      .toBeValid();
  });
});
