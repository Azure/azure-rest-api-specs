import { describe, expect, it } from "vitest";
import { expectFindings, lint, lintTargets } from "./tester.ts";

describe("route-casing", () => {
  it("flags uppercase and hyphenated route segments and actions", async () => {
    expect(
      await lintTargets(
        "route-casing",
        `
        @route("/widgetExports") @get op camel(): void;
        @route("/widgets/{id}/egress-policy") @get op kebab(@path id: string): void;
        @route("/widgets/{id}:runAgent") @post op action(@path id: string): void;
        @route("/widget_exports/{widgetId}") @get op parameterName(@path widgetId: string): void;
        @route("/openai/v1/fineTuning") @get op openai(): void;
        `,
      ),
    ).toEqual(["camel", "kebab", "action"]);
  });

  it("suggests the snake_case form", async () => {
    const [result] = await lint("route-casing", `@route("/redTeams") @get op list(): void;`);
    expect(result.message).toContain('"red_teams"');
  });
});

describe("flat-routes", () => {
  it("flags a route that starts with two static segments", async () => {
    expect(
      await lintTargets(
        "flat-routes",
        `
        @route("/inventory/widgets") @get op prefixed(): void;
        @route("/widgets/components") @get op nested(): void;
        @route("/widget_components") @get op flat(): void;
        @route("/widgets/{id}/versions/{version}") @get op contained(@path id: string, @path version: string): void;
        @route("/agents/{name}/endpoint/sessions") @get op singleton(@path name: string): void;
        @route("/openai/v1/responses") @get op openai(): void;
        `,
      ),
    ).toEqual(["prefixed", "nested"]);
  });
});

describe("action-separator", () => {
  it("flags actions written as path segments", async () => {
    expect(
      await lintTargets(
        "action-separator",
        `
        @route("/widgets/{id}/cancel") @post op cancel(@path id: string): void;
        @route("/widgets/{id}/startPendingUpload") @post op upload(@path id: string): void;
        @route("/widgets/{id}:cancel") @post op separated(@path id: string): void;
        @route("/agents/{name}/transfer_targets") @get op compound(@path name: string): void;
        @route("/widgets/{id}/content") @get op noun(@path id: string): void;
        @route("/openai/v1/responses/{id}/cancel") @post op openai(@path id: string): void;
        `,
      ),
    ).toEqual(["cancel", "upload"]);
  });

  it("suggests the colon form", async () => {
    const [result] = await lint(
      "action-separator",
      `@route("/widgets/{id}/cancel") @post op cancel(@path id: string): void;`,
    );
    expect(result.message).toContain('"/widgets/{id}:cancel"');
  });
});

describe("job-route-naming", () => {
  it("flags bare, nested and singular job collections", async () => {
    const results = await lint(
      "job-route-naming",
      `
      @route("/jobs") @get op bare(): void;
      @route("/widget_exports/jobs") @get op nested(): void;
      @route("/widget_export_job/{id}") @get op singular(@path id: string): void;
      @route("/widget_export_jobs/{id}") @get op valid(@path id: string): void;
      @route("/openai/v1/fine_tuning/jobs") @get op openai(): void;
      `,
    );
    expectFindings(results, [["bare"], ["nested"], ["singular", '"widget_export_jobs"']]);
  });
});
