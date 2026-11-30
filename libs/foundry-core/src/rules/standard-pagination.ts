import { createRule, isList, paramMessage, type Model } from "@typespec/compiler";
import type { HttpOperation, HttpStatusCodesEntry } from "@typespec/http";
import {
  createReporter,
  defaultExcludeOptions,
  excludeOptionSchema,
  getFoundryHttpOperations,
  getRuleUrl,
} from "./utils.ts";

const pagedResultProperties = ["data", "first_id", "last_id", "has_more"];
const pageQueryParameters = ["limit", "order", "after", "before"];

function isSuccess(statusCodes: HttpStatusCodesEntry): boolean {
  if (statusCodes === "*") return false;
  if (typeof statusCodes === "number") return statusCodes >= 200 && statusCodes < 300;
  return statusCodes.start >= 200 && statusCodes.end < 300;
}

function getPropertyNames(model: Model): Set<string> {
  const names = new Set<string>();
  for (let current: Model | undefined = model; current; current = current.baseModel) {
    for (const name of current.properties.keys()) names.add(name);
  }
  return names;
}

/** Returns true when a success response has the AgentsPagedResult cursor shape. */
function returnsPagedResult(httpOperation: HttpOperation): boolean {
  return httpOperation.responses.some(
    (response) =>
      isSuccess(response.statusCodes) &&
      response.responses.some((content) => {
        const type = content.body?.type;
        if (type?.kind !== "Model") return false;
        const names = getPropertyNames(type);
        return pagedResultProperties.every((name) => names.has(name));
      }),
  );
}

export const standardPaginationRule = createRule({
  name: "standard-pagination",
  severity: "warning",
  description:
    "List operations must spread CommonPageQueryParameters and return AgentsPagedResult<T>.",
  url: getRuleUrl("standard-pagination"),
  messages: {
    response:
      "Return AgentsPagedResult<T> from this list operation so that it uses the shared cursor contract: data, first_id, last_id and has_more.",
    parameters: paramMessage`Spread CommonPageQueryParameters into this list operation; it is missing the ${"missing"} query parameter(s).`,
  },
  defaultOptions: defaultExcludeOptions,
  optionSchema: excludeOptionSchema,
  create(context) {
    const reportResponse = createReporter(context);
    const reportParameters = createReporter(context);
    return {
      exit(program) {
        for (const httpOperation of getFoundryHttpOperations(program)) {
          const operation = httpOperation.operation;
          if (!isList(program, operation)) continue;
          if (!returnsPagedResult(httpOperation)) {
            reportResponse({ messageId: "response", target: operation });
          }
          const queryNames = new Set(
            httpOperation.parameters.parameters
              .filter((parameter) => parameter.type === "query")
              .map((parameter) => parameter.name),
          );
          const missing = pageQueryParameters.filter((name) => !queryNames.has(name));
          if (missing.length > 0) {
            reportParameters({
              messageId: "parameters",
              target: operation,
              format: { missing: missing.map((name) => `"${name}"`).join(", ") },
            });
          }
        }
      },
    };
  },
});
