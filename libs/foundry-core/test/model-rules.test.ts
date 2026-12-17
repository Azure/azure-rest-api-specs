import { describe, it } from "vitest";
import { t } from "@typespec/compiler/testing";
import { at, testRule } from "./tester.ts";

describe("enum-value-casing", () => {
  it("flags non-snake_case values that appear on the wire", async () => {
    const rule = await testRule("enum-value-casing");
    await rule
      .expect(t.code`
      union WidgetState { string, ${t.unionVariant("inProgress")}: "InProgress", done: "done" }
      enum WidgetKind { ${t.enumMember("Basic")}, advanced }
      union EventType { string, delta: "response.output_text.delta" }
      union FeatureKeys { widgets_v1_preview: "Widgets=V1Preview" }
      model Widget { state: WidgetState; kind: WidgetKind; event: EventType; ${t.modelProperty("flavor")}: "PlainOld"; }
      @route("/widgets") @post op create(
        @body widget: Widget,
        @header("Foundry-Features") features?: FeatureKeys,
      ): Widget;
      enum Versions { v1: "2025-01-01-preview" }
      `)
      .toEmitDiagnostics(({ inProgress, Basic, flavor }) => [
        at(inProgress, /"in_progress"/),
        at(Basic),
        at(flavor),
      ]);
  });
});

describe("use-foundry-timestamp", () => {
  it("flags date-time properties that do not use FoundryTimestamp", async () => {
    const rule = await testRule("use-foundry-timestamp");
    await rule
      .expect(t.code`
        @encode(DateTimeKnownEncoding.unixTimestamp, int32)
        scalar FoundryTimestamp extends utcDateTime;
        model Widget {
          created_at: FoundryTimestamp;
          ${t.modelProperty("updated_at")}: utcDateTime;
          ${t.modelProperty("expires_at")}?: offsetDateTime | null;
          @encode(DateTimeKnownEncoding.unixTimestamp, int32) ${t.modelProperty("deleted_at")}: utcDateTime;
          birthday: plainDate;
        }
        `)
      .toEmitDiagnostics(({ updated_at, expires_at, deleted_at }) => [
        at(updated_at),
        at(expires_at),
        at(deleted_at),
      ]);
  });
});

describe("no-object-marker", () => {
  it("flags object properties that repeat the model type", async () => {
    const rule = await testRule("no-object-marker");
    await rule
      .expect(t.code`
        model Widget { ${t.modelProperty("object")}: "widget"; id: string; }
        model Gadget { object: string; }
        @discriminator("object") model Thing { object: string; }
        model Sprocket extends Thing { object: "sprocket"; }
        `)
      .toEmitDiagnostics(({ object }) => [at(object)]);
  });
});

describe("use-union-variant-reference", () => {
  it("flags literals that repeat a named variant of the base property", async () => {
    const rule = await testRule("use-union-variant-reference");
    await rule
      .expect(t.code`
      union TriggerType { string, timer: "timer", webhook: "webhook" }
      @discriminator("type") model Trigger { type: TriggerType; }
      model TimerTrigger extends Trigger { ${t.modelProperty("type")}: "timer"; }
      model WebhookTrigger extends Trigger { type: TriggerType.webhook; }
      model ScheduleTrigger extends Trigger { type: "schedule"; }
      model SharedShape { type: "timer"; }
      @discriminator("type") model Alarm { type: TriggerType; }
      model SpreadAlarm extends Alarm { ...SharedShape; }
      `)
      .toEmitDiagnostics(({ type }) => [at(type, /"TriggerType\.timer"/)]);
  });
});

describe("extensible-output-union", () => {
  it("flags closed unions and enums that appear in responses", async () => {
    const rule = await testRule("extensible-output-union");
    await rule
      .expect(t.code`
      union ${t.union("WidgetState")} { active: "active", deleted: "deleted" }
      union WidgetColor { string, red: "red" }
      enum ${t.enum("WidgetKind")} { basic, advanced }
      union InputMode { immediate: "immediate", deferred: "deferred" }
      model Widget {
        state: WidgetState;
        color: WidgetColor;
        kind: WidgetKind;
        ${t.modelProperty("size")}: "small" | "large";
        @visibility(Lifecycle.Create) mode?: InputMode;
      }
      @route("/widgets") @post op create(@body widget: Widget, @query order?: "asc" | "desc"): Widget;
      `)
      .toEmitDiagnostics(({ WidgetState, WidgetKind, size }) => [
        at(WidgetState, /Add a "string" variant/),
        at(WidgetKind, /Replace enum/),
        at(size.type, /inline closed union/),
      ]);
  });

  it("ignores request types carried by a templated operation's error model", async () => {
    const rule = await testRule("extensible-output-union");
    await rule
      .expect(`
      union InputMode { immediate: "immediate", deferred: "deferred" }
      model Request { mode: InputMode; }
      model ApiError { message: string; }
      op WidgetOperation<Params extends Reflection.Model>(...Params):
        { id: string } | (ApiError & { @header("x-ms-error-code") code?: string });
      @route("/widgets") @post op create is WidgetOperation<{ @body request: Request }>;
      `)
      .toBeValid();
  });

  it("does not reach sibling models through a shared base", async () => {
    const rule = await testRule("extensible-output-union");
    await rule
      .expect(t.code`
      union Severity { low: "low", high: "high" }
      union ${t.union("Color")} { red: "red", blue: "blue" }
      @discriminator("kind") model Shape { kind: string; }
      model Circle extends Shape { kind: "circle"; color: Color; }
      model Alert extends Shape { kind: "alert"; severity: Severity; }
      @route("/circles") @get op getCircle(): Circle;
      @route("/shapes") @post op addShape(@body shape: Shape): void;
      `)
      .toEmitDiagnostics(({ Color }) => [at(Color, /Add a "string" variant/)]);
  });
});
