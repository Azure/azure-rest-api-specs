import { describe, it } from "vitest";
import { t } from "@typespec/compiler/testing";
import { at, testRule, foundryTemplates } from "./tester.ts";

describe("use-data-plane-operation", () => {
  it("flags raw HTTP operations but accepts the Foundry templates and their derivatives", async () => {
    const rule = await testRule("use-data-plane-operation");
    await rule
      .expect(t.code`
        ${foundryTemplates}
        model Widget { id: string; }
        @route("/widgets/{id}") @get op ${t.op("raw")}(@path id: string): Widget;
        @route("/widgets") @get op templated is FoundryDataPlaneOperation<{}, Widget>;
        @route("/widget_jobs/{job_id}") interface WidgetJobs { get is queryJobStatus<Widget>; }
        @route("/openai/v1/widgets") @get op openai(): Widget;
        `)
      .toEmitDiagnostics(({ raw }) => [at(raw)]);
  });

  it("accepts the Foundry Core library operation signature", async () => {
    const rule = await testRule("use-data-plane-operation");
    await rule
      .expect(`
        namespace Microsoft.Foundry.Core.Foundations {
          op Operation<Params extends Reflection.Model, Response>(...Params): Response;
        }
        @route("/widgets") @get op list is Microsoft.Foundry.Core.Foundations.Operation<{}, string>;
        `)
      .toBeValid();
  });
});

describe("preview-feature-key", () => {
  const operation = (keyType: string) => `
    ${foundryTemplates}
    @route("/widgets") @post op create is FoundryDataPlaneOperation<
      { @header("Foundry-Features") foundry_features: ${keyType} },
      void
    >;
  `;

  it("accepts keys whose member names match the feature and version", async () => {
    const rule = await testRule("preview-feature-key");
    await rule
      .expect(`
        union FoundryFeaturesOptInKeys {
          evaluations_v1_preview: "Evaluations=V1Preview",
          github_copilot_v2_preview: "GitHubCopilot=V2Preview",
        }
        ${operation("FoundryFeaturesOptInKeys.evaluations_v1_preview")}
        `)
      .toBeValid();
  });

  it("flags malformed values and mismatched member names", async () => {
    const rule = await testRule("preview-feature-key");
    await rule
      .expect(t.code`
      union FoundryFeaturesOptInKeys {
        ${t.unionVariant("widgets_v1_preview")}: "widgets-preview",
        ${t.unionVariant("widget_v2_preview")}: "Gadgets=V2Preview",
        ${t.unionVariant("gadgets_v1_preview")}: "Gadgets=V2Preview",
      }
      ${operation("FoundryFeaturesOptInKeys")}
      `)
      .toEmitDiagnostics(({ widgets_v1_preview, widget_v2_preview, gadgets_v1_preview }) => [
        at(widgets_v1_preview, /FeatureName=V<n>Preview/),
        at(widget_v2_preview, /"gadgets_v2_preview"/),
        at(gadgets_v1_preview, /"gadgets_v2_preview"/),
      ]);
  });

  it("flags a hand-written literal header value", async () => {
    const rule = await testRule("preview-feature-key");
    await rule
      .expect(
        t.code`@route("/widgets") @post op create(@header("Foundry-Features") ${t.modelProperty("foundry_features")}: "widgets"): void;`,
      )
      .toEmitDiagnostics(({ foundry_features }) => [at(foundry_features)]);
  });
});

describe("standard-pagination", () => {
  it("accepts AgentsPagedResult with the common page query parameters", async () => {
    const rule = await testRule("standard-pagination");
    await rule
      .expect(`
        ${foundryTemplates}
        model Widget { id: string; }
        @route("/widgets") @get @list op list is FoundryDataPlaneOperation<CommonPageQueryParameters, AgentsPagedResult<Widget>>;
        `)
      .toBeValid();
  });

  it("flags other page shapes and missing query parameters", async () => {
    const rule = await testRule("standard-pagination");
    await rule
      .expect(t.code`
      ${foundryTemplates}
      model Widget { id: string; }
      model WidgetPage { @pageItems value: Widget[]; @nextLink nextLink?: url; }
      @route("/widgets") @get @list op ${t.op("list")} is FoundryDataPlaneOperation<{ @query limit?: int32 }, WidgetPage>;
      `)
      .toEmitDiagnostics(({ list }) => [
        at(list, /AgentsPagedResult<T>/),
        at(list, /"order", "after", "before"/),
      ]);
  });
});

describe("use-job-templates", () => {
  it("accepts the job templates with a JobLike model", async () => {
    const rule = await testRule("use-job-templates");
    await rule
      .expect(`
        ${foundryTemplates}
        model WidgetExportJob is JobLike<string, string>;
        @route("/widget_export_jobs") interface WidgetExportJobs {
          create is postJob<WidgetExportJob>;
          getStatus is queryJobStatus<WidgetExportJob>;
          list is listJobs<WidgetExportJob>;
          cancel is cancelJob<WidgetExportJob>;
          delete is deleteJob;
        }
        `)
      .toBeValid();
  });

  it("flags hand-written lifecycle operations and job models that are not JobLike", async () => {
    const rule = await testRule("use-job-templates");
    await rule
      .expect(t.code`
      ${foundryTemplates}
      model ${t.model("WidgetExportJob")} { id: string; status: string; }
      @route("/widget_export_jobs") interface WidgetExportJobs {
        create is postJob<WidgetExportJob>;
        @get ${t.op("getStatus")} is FoundryDataPlaneOperation<{ @path jobId: string }, WidgetExportJob>;
        @route("{jobId}/files") @get files is FoundryDataPlaneOperation<{ @path jobId: string }, string[]>;
      }
      `)
      .toEmitDiagnostics(({ WidgetExportJob, getStatus }) => [
        at(WidgetExportJob, /JobLike/),
        at(getStatus, /queryJobStatus/),
      ]);
  });
});

describe("complete-job-operations", () => {
  it("flags a job collection that is missing standard operations", async () => {
    const rule = await testRule("complete-job-operations");
    await rule
      .expect(t.code`
      ${foundryTemplates}
      model WidgetExportJob is JobLike<string, string>;
      @route("/widget_export_jobs") interface WidgetExportJobs {
        ${t.op("create")} is postJob<WidgetExportJob>;
        getStatus is queryJobStatus<WidgetExportJob>;
      }
      `)
      .toEmitDiagnostics(({ create }) => [at(create, /list, cancel, delete/)]);
  });

  it("accepts all five operations", async () => {
    const rule = await testRule("complete-job-operations");
    await rule
      .expect(`
        ${foundryTemplates}
        model WidgetExportJob is JobLike<string, string>;
        @route("/widget_export_jobs") interface WidgetExportJobs {
          create is postJob<WidgetExportJob>;
          getStatus is queryJobStatus<WidgetExportJob>;
          list is listJobs<WidgetExportJob>;
          @route("{job_id}:cancel") cancel is cancelJob<WidgetExportJob>;
          delete is deleteJob;
        }
        `)
      .toBeValid();
  });
});
