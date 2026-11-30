import { describe, expect, it } from "vitest";
import {
  diagnose,
  expectFindings,
  foundryTemplates,
  lint,
  lintTargets,
  lintWithRuleSet,
} from "./tester.ts";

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
    expect(results.map((result) => result.rule).sort()).toEqual([
      "action-separator",
      "property-casing",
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
        @route("{jobId}:cancel") cancel is cancelJob<WidgetExportJob>;
        delete is deleteJob;
      }
      `,
      "data-plane",
    );
    expect(results).toEqual([]);
  });
});

describe("exclude option", () => {
  const widgets = `
    namespace Contoso.Widgets;
    model Widget { widgetId: string; displayName: string; }
    model Gadget { gadgetId: string; }
    model WidgetExtra { extraId: string; }
    interface WidgetOperations {
      @route("/widgets") @get list(@query pageSize?: int32): Widget[];
    }
    alias Paging = { @query nextToken?: string; maxCount?: int32 };
    model Page { ...Paging; }
  `;

  it("skips excluded declarations and their members, matching whole path segments", async () => {
    const results = await lint("property-casing", widgets, {
      exclude: [
        "Contoso.Widgets.Widget",
        "Contoso.Widgets.Gadget.gadgetId",
        "Contoso.Widgets.Paging",
      ],
    });
    // Excluding Widget does not exclude WidgetExtra.
    expect(results.map((result) => result.target)).toEqual(["extraId"]);
  });

  it("includes a blockless namespace in the paths of block namespaces that follow it", async () => {
    const results = await lint(
      "property-casing",
      `
      namespace Contoso;
      namespace Widgets { model Widget { widgetId: string; } }
      model Gadget { gadgetId: string; }
      `,
      { exclude: ["Contoso.Widgets.Widget"] },
    );
    expect(results.map((result) => result.target)).toEqual(["gadgetId"]);
  });

  it("names operations by interface and operation", async () => {
    const results = await lint(
      "route-casing",
      `
      @service
      namespace Contoso.Widgets {
        interface Legacy { @route("/legacyWidgets") @get list(): void; }
        interface Current { @route("/newWidgets") @get list(): void; }
      }
      `,
      { exclude: ["Contoso.Widgets.Legacy.list"] },
    );
    expectFindings(results, [["list", "newWidgets"]]);
  });

  it.each([{ exclude: "Contoso.Widgets.Widget" }, { exclude: [""] }, { excludes: [] }])(
    "rejects invalid options: %j",
    async (options) => {
      const diagnostics = await diagnose("property-casing", "", options);
      expect(diagnostics.map((diagnostic) => diagnostic.code)).toEqual(["invalid-rule-options"]);
    },
  );

  it("supports #suppress for intentional exceptions", async () => {
    expect(
      await lintTargets(
        "property-casing",
        `
        model Widget {
          #suppress "@azure-tools/typespec-foundry-core/property-casing" "External contract"
          widgetId: string;
        }
        `,
      ),
    ).toEqual([]);
  });
});

describe("Foundry Core library templates", () => {
  it("are accepted wherever the spec templates are", async () => {
    const results = await lint(
      "use-job-templates",
      `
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
      `,
    );
    expect(results).toEqual([]);
  });
});
