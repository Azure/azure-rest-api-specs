import { describe, expect, it } from "vitest";
import { expectFindings, foundryTemplates, lint, lintTargets } from "./tester.ts";

describe("use-data-plane-operation", () => {
  it("flags raw HTTP operations but accepts the Foundry templates and their derivatives", async () => {
    expect(
      await lintTargets(
        "use-data-plane-operation",
        `
        ${foundryTemplates}
        model Widget { id: string; }
        @route("/widgets/{id}") @get op raw(@path id: string): Widget;
        @route("/widgets") @get op templated is FoundryDataPlaneOperation<{}, Widget>;
        @route("/widget_jobs/{job_id}") interface WidgetJobs { get is queryJobStatus<Widget>; }
        @route("/openai/v1/widgets") @get op openai(): Widget;
        `,
      ),
    ).toEqual(["raw"]);
  });

  it("accepts the Foundry Core library operation signature", async () => {
    expect(
      await lintTargets(
        "use-data-plane-operation",
        `
        namespace Microsoft.Foundry.Core.Foundations {
          op Operation<Params extends Reflection.Model, Response>(...Params): Response;
        }
        @route("/widgets") @get op list is Microsoft.Foundry.Core.Foundations.Operation<{}, string>;
        `,
      ),
    ).toEqual([]);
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
    expect(
      await lintTargets(
        "preview-feature-key",
        `
        union FoundryFeaturesOptInKeys {
          evaluations_v1_preview: "Evaluations=V1Preview",
          github_copilot_v2_preview: "GitHubCopilot=V2Preview",
        }
        ${operation("FoundryFeaturesOptInKeys.evaluations_v1_preview")}
        `,
      ),
    ).toEqual([]);
  });

  it("flags malformed values and mismatched member names", async () => {
    const results = await lint(
      "preview-feature-key",
      `
      union FoundryFeaturesOptInKeys {
        widgets_v1_preview: "widgets-preview",
        widget_v2_preview: "Gadgets=V2Preview",
        gadgets_v1_preview: "Gadgets=V2Preview",
      }
      ${operation("FoundryFeaturesOptInKeys")}
      `,
    );
    expectFindings(results, [
      ["widgets_v1_preview", "FeatureName=V<n>Preview"],
      ["widget_v2_preview", '"gadgets_v2_preview"'],
      ["gadgets_v1_preview", '"gadgets_v2_preview"'],
    ]);
  });

  it("flags a hand-written literal header value", async () => {
    expect(await lintTargets("preview-feature-key", operation(`"widgets"`))).toEqual([
      "foundry_features",
    ]);
  });
});

describe("standard-pagination", () => {
  it("accepts AgentsPagedResult with the common page query parameters", async () => {
    expect(
      await lintTargets(
        "standard-pagination",
        `
        ${foundryTemplates}
        model Widget { id: string; }
        @route("/widgets") @get @list op list is FoundryDataPlaneOperation<CommonPageQueryParameters, AgentsPagedResult<Widget>>;
        `,
      ),
    ).toEqual([]);
  });

  it("flags other page shapes and missing query parameters", async () => {
    const results = await lint(
      "standard-pagination",
      `
      ${foundryTemplates}
      model Widget { id: string; }
      model WidgetPage { @pageItems value: Widget[]; @nextLink nextLink?: url; }
      @route("/widgets") @get @list op list is FoundryDataPlaneOperation<{ @query limit?: int32 }, WidgetPage>;
      `,
    );
    expectFindings(results, [
      ["list", "AgentsPagedResult<T>"],
      ["list", '"order", "after", "before"'],
    ]);
  });
});

describe("use-job-templates", () => {
  it("accepts the job templates with a JobLike model", async () => {
    expect(
      await lintTargets(
        "use-job-templates",
        `
        ${foundryTemplates}
        model WidgetExportJob is JobLike<string, string>;
        @route("/widget_export_jobs") interface WidgetExportJobs {
          create is postJob<WidgetExportJob>;
          getStatus is queryJobStatus<WidgetExportJob>;
          list is listJobs<WidgetExportJob>;
          cancel is cancelJob<WidgetExportJob>;
          delete is deleteJob;
        }
        `,
      ),
    ).toEqual([]);
  });

  it("flags hand-written lifecycle operations and job models that are not JobLike", async () => {
    const results = await lint(
      "use-job-templates",
      `
      ${foundryTemplates}
      model WidgetExportJob { id: string; status: string; }
      @route("/widget_export_jobs") interface WidgetExportJobs {
        create is postJob<WidgetExportJob>;
        @get getStatus is FoundryDataPlaneOperation<{ @path jobId: string }, WidgetExportJob>;
        @route("{jobId}/files") @get files is FoundryDataPlaneOperation<{ @path jobId: string }, string[]>;
      }
      `,
    );
    expectFindings(results, [
      ["WidgetExportJob", "JobLike"],
      ["getStatus", "queryJobStatus"],
    ]);
  });
});

describe("complete-job-operations", () => {
  it("flags a job collection that is missing standard operations", async () => {
    const results = await lint(
      "complete-job-operations",
      `
      ${foundryTemplates}
      model WidgetExportJob is JobLike<string, string>;
      @route("/widget_export_jobs") interface WidgetExportJobs {
        create is postJob<WidgetExportJob>;
        getStatus is queryJobStatus<WidgetExportJob>;
      }
      `,
    );
    expectFindings(results, [["create", "list, cancel, delete"]]);
  });

  it("accepts all five operations", async () => {
    expect(
      await lintTargets(
        "complete-job-operations",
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
      ),
    ).toEqual([]);
  });
});
