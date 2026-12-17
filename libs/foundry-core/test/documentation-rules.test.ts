import { describe, it } from "vitest";
import { t } from "@typespec/compiler/testing";
import { at, testRule } from "./tester.ts";

const createOperation = `@route("/widgets") @post op create(@body widget: Widget): Widget;`;

describe("document-service-default", () => {
  it("flags request properties whose default is not documented in the standard form", async () => {
    const rule = await testRule("document-service-default");
    await rule
      .expect(t.code`
        model Widget {
          /** If omitted, the service defaults to false. */
          recursive?: boolean = false;
          /** Defaults to 10 when not specified. */
          ${t.modelProperty("depth")}?: int32 = 10;
          @visibility(Lifecycle.Read) state?: string = "active";
        }
        ${createOperation}
        @route("/widgets") @get op list(@query ${t.modelProperty("limit")}?: int32 = 20): Widget[];
        `)
      .toEmitDiagnostics(({ depth, limit }) => [at(depth), at(limit)]);
  });
});

describe("document-numeric-range", () => {
  it("flags request properties whose documentation omits a bound", async () => {
    const rule = await testRule("document-numeric-range");
    await rule
      .expect(t.code`
      model Widget {
        /** Optional finite positive number of hours to analyze, up to 2,160. */
        @minValueExclusive(0) @maxValue(2160) lookback_hours?: float64;
        @doc("The percentage of traffic to route. Must be between 0 and 100.")
        @minValue(0) @maxValue(100) traffic_percentage: int32;
        /** The satisfaction grade. */
        @minValue(1) @maxValue(5) ${t.modelProperty("grade")}: int32;
        /** Items processed so far. */
        @visibility(Lifecycle.Read) @minValue(0) processed: int64;
      }
      ${createOperation}
      `)
      .toEmitDiagnostics(({ grade }) => [at(grade, /at least 1 and at most 5/)]);
  });
});

describe("document-string-length", () => {
  it("flags request strings whose documentation omits the length limit", async () => {
    const rule = await testRule("document-string-length");
    await rule
      .expect(t.code`
      model Widget {
        @doc("The name of the widget, from 1 to 128 characters.")
        @minLength(1) @maxLength(128) name: string;
        /** A short label of up to 64 characters. */
        @minLength(1) @maxLength(64) label: string;
        /** The widget description. */
        @maxLength(1024) ${t.modelProperty("description")}?: string;
        /** The widget code. */
        @minLength(3) @maxLength(8) ${t.modelProperty("code")}: string;
      }
      ${createOperation}
      `)
      .toEmitDiagnostics(({ description, code }) => [
        at(description, /up to 1,024 characters/),
        at(code, /from 3 to 8 characters/),
      ]);
  });
});
