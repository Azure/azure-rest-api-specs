import { describe, it } from "vitest";
import { t } from "@typespec/compiler/testing";
import { at, testRule } from "./tester.ts";

describe("route-casing", () => {
  it("flags uppercase and hyphenated route segments and actions", async () => {
    const rule = await testRule("route-casing");
    await rule
      .expect(t.code`
        @route("/widgetExports") @get op ${t.op("camel")}(): void;
        @route("/widgets/{id}/egress-policy") @get op ${t.op("kebab")}(@path id: string): void;
        @route("/widgets/{id}:runAgent") @post op ${t.op("action")}(@path id: string): void;
        @route("/widget_exports/{widgetId}") @get op parameterName(@path widgetId: string): void;
        @route("/openai/v1/fineTuning") @get op openai(): void;
        `)
      .toEmitDiagnostics(({ camel, kebab, action }) => [at(camel), at(kebab), at(action)]);
  });

  it("suggests the snake_case form", async () => {
    const rule = await testRule("route-casing");
    await rule
      .expect(t.code`@route("/redTeams") @get op ${t.op("list")}(): void;`)
      .toEmitDiagnostics(({ list }) => [at(list, /"red_teams"/)]);
  });
});

describe("flat-routes", () => {
  it("flags a route that starts with two static segments", async () => {
    const rule = await testRule("flat-routes");
    await rule
      .expect(t.code`
        @route("/inventory/widgets") @get op ${t.op("prefixed")}(): void;
        @route("/widgets/components") @get op ${t.op("nested")}(): void;
        @route("/widget_components") @get op flat(): void;
        @route("/widgets/{id}/versions/{version}") @get op contained(@path id: string, @path version: string): void;
        @route("/agents/{name}/endpoint/sessions") @get op singleton(@path name: string): void;
        @route("/openai/v1/responses") @get op openai(): void;
        `)
      .toEmitDiagnostics(({ prefixed, nested }) => [at(prefixed), at(nested)]);
  });
});

describe("action-separator", () => {
  it("flags actions written as path segments", async () => {
    const rule = await testRule("action-separator");
    await rule
      .expect(t.code`
        @route("/widgets/{id}/cancel") @post op ${t.op("cancel")}(@path id: string): void;
        @route("/widgets/{id}/startPendingUpload") @post op ${t.op("upload")}(@path id: string): void;
        @route("/widgets/{id}:cancel") @post op separated(@path id: string): void;
        @route("/agents/{name}/transfer_targets") @get op compound(@path name: string): void;
        @route("/widgets/{id}/content") @get op noun(@path id: string): void;
        @route("/openai/v1/responses/{id}/cancel") @post op openai(@path id: string): void;
        `)
      .toEmitDiagnostics(({ cancel, upload }) => [at(cancel), at(upload)]);
  });

  it("suggests the colon form", async () => {
    const rule = await testRule("action-separator");
    await rule
      .expect(
        t.code`@route("/widgets/{id}/cancel") @post op ${t.op("cancel")}(@path id: string): void;`,
      )
      .toEmitDiagnostics(({ cancel }) => [at(cancel, /"\/widgets\/\{id\}:cancel"/)]);
  });
});

describe("job-route-naming", () => {
  it("flags bare, nested and singular job collections", async () => {
    const rule = await testRule("job-route-naming");
    await rule
      .expect(t.code`
      @route("/jobs") @get op ${t.op("bare")}(): void;
      @route("/widget_exports/jobs") @get op ${t.op("nested")}(): void;
      @route("/widget_export_job/{id}") @get op ${t.op("singular")}(@path id: string): void;
      @route("/widget_export_jobs/{id}") @get op valid(@path id: string): void;
      @route("/openai/v1/fine_tuning/jobs") @get op openai(): void;
      `)
      .toEmitDiagnostics(({ bare, nested, singular }) => [
        at(bare),
        at(nested),
        at(singular, /"widget_export_jobs"/),
      ]);
  });
});
