import { describe, expect, it } from "vitest";
import { expectFindings, lint, lintTargets } from "./tester.ts";

describe("enum-value-casing", () => {
  it("flags non-snake_case values that appear on the wire", async () => {
    const results = await lint(
      "enum-value-casing",
      `
      union WidgetState { string, inProgress: "InProgress", done: "done" }
      enum WidgetKind { Basic, advanced }
      union EventType { string, delta: "response.output_text.delta" }
      union FeatureKeys { widgets_v1_preview: "Widgets=V1Preview" }
      model Widget { state: WidgetState; kind: WidgetKind; event: EventType; flavor: "PlainOld"; }
      @route("/widgets") @post op create(
        @body widget: Widget,
        @header("Foundry-Features") features?: FeatureKeys,
      ): Widget;
      enum Versions { v1: "2025-01-01-preview" }
      `,
    );
    expectFindings(results, [["inProgress", '"in_progress"'], ["Basic"], ["flavor"]]);
  });
});

describe("use-foundry-timestamp", () => {
  it("flags date-time properties that do not use FoundryTimestamp", async () => {
    expect(
      await lintTargets(
        "use-foundry-timestamp",
        `
        @encode(DateTimeKnownEncoding.unixTimestamp, int32)
        scalar FoundryTimestamp extends utcDateTime;
        model Widget {
          created_at: FoundryTimestamp;
          updated_at: utcDateTime;
          expires_at?: offsetDateTime | null;
          @encode(DateTimeKnownEncoding.unixTimestamp, int32) deleted_at: utcDateTime;
          birthday: plainDate;
        }
        `,
      ),
    ).toEqual(["updated_at", "expires_at", "deleted_at"]);
  });
});

describe("no-object-marker", () => {
  it("flags object properties that repeat the model type", async () => {
    expect(
      await lintTargets(
        "no-object-marker",
        `
        model Widget { object: "widget"; id: string; }
        model Gadget { object: string; }
        @discriminator("object") model Thing { object: string; }
        model Sprocket extends Thing { object: "sprocket"; }
        `,
      ),
    ).toEqual(["object"]);
  });
});

describe("use-union-variant-reference", () => {
  it("flags literals that repeat a named variant of the base property", async () => {
    const results = await lint(
      "use-union-variant-reference",
      `
      union TriggerType { string, timer: "timer", webhook: "webhook" }
      @discriminator("type") model Trigger { type: TriggerType; }
      model TimerTrigger extends Trigger { type: "timer"; }
      model WebhookTrigger extends Trigger { type: TriggerType.webhook; }
      model ScheduleTrigger extends Trigger { type: "schedule"; }
      model SharedShape { type: "timer"; }
      @discriminator("type") model Alarm { type: TriggerType; }
      model SpreadAlarm extends Alarm { ...SharedShape; }
      `,
    );
    expectFindings(results, [["type", '"TriggerType.timer"']]);
  });
});

describe("extensible-output-union", () => {
  it("flags closed unions and enums that appear in responses", async () => {
    const results = await lint(
      "extensible-output-union",
      `
      union WidgetState { active: "active", deleted: "deleted" }
      union WidgetColor { string, red: "red" }
      enum WidgetKind { basic, advanced }
      union InputMode { immediate: "immediate", deferred: "deferred" }
      model Widget {
        state: WidgetState;
        color: WidgetColor;
        kind: WidgetKind;
        size: "small" | "large";
        @visibility(Lifecycle.Create) mode?: InputMode;
      }
      @route("/widgets") @post op create(@body widget: Widget, @query order?: "asc" | "desc"): Widget;
      `,
    );
    expectFindings(results, [
      ["WidgetState", 'Add a "string" variant'],
      ["WidgetKind", "Replace enum"],
      ['"small" | "large"', "inline closed union"],
    ]);
  });

  it("ignores request types carried by a templated operation's error model", async () => {
    const results = await lint(
      "extensible-output-union",
      `
      union InputMode { immediate: "immediate", deferred: "deferred" }
      model Request { mode: InputMode; }
      model ApiError { message: string; }
      op WidgetOperation<Params extends Reflection.Model>(...Params):
        { id: string } | (ApiError & { @header("x-ms-error-code") code?: string });
      @route("/widgets") @post op create is WidgetOperation<{ @body request: Request }>;
      `,
    );
    expectFindings(results, []);
  });

  it("does not reach sibling models through a shared base", async () => {
    const results = await lint(
      "extensible-output-union",
      `
      union Severity { low: "low", high: "high" }
      union Color { red: "red", blue: "blue" }
      @discriminator("kind") model Shape { kind: string; }
      model Circle extends Shape { kind: "circle"; color: Color; }
      model Alert extends Shape { kind: "alert"; severity: Severity; }
      @route("/circles") @get op getCircle(): Circle;
      @route("/shapes") @post op addShape(@body shape: Shape): void;
      `,
    );
    expectFindings(results, [["Color", 'Add a "string" variant']]);
  });
});
