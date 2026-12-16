import { createRule, paramMessage } from "@typespec/compiler";
import { createReporter, getRuleUrl } from "./rule-helpers.ts";
import { formatRoute } from "./routes.ts";
import { getOperationAnalysis } from "./operation-analysis.ts";
import { toSnakeCase } from "./naming.ts";

/** Verbs that name an action rather than a resource when they start the final route segment. */
const actionVerbs = new Set([
  "abort",
  "activate",
  "approve",
  "archive",
  "cancel",
  "clone",
  "commit",
  "complete",
  "copy",
  "create",
  "deactivate",
  "delete",
  "deploy",
  "disable",
  "dispatch",
  "download",
  "enable",
  "end",
  "estimate",
  "execute",
  "export",
  "generate",
  "get",
  "import",
  "invoke",
  "list",
  "pause",
  "promote",
  "publish",
  "reject",
  "reset",
  "restart",
  "restore",
  "resume",
  "retry",
  "revoke",
  "run",
  "search",
  "start",
  "stop",
  "submit",
  "suspend",
  "sync",
  "terminate",
  "transfer",
  "trigger",
  "unarchive",
  "undeploy",
  "unpublish",
  "update",
  "upload",
  "validate",
]);

/**
 * Returns true for a verb phrase such as `cancel` or `startPendingUpload`. A compound that ends in
 * a plural noun, such as `transfer_targets`, names a collection instead.
 */
function isActionSegment(segment: string): boolean {
  const words = toSnakeCase(segment).split("_");
  const last = words[words.length - 1];
  return actionVerbs.has(words[0]) && (words.length === 1 || !last.endsWith("s"));
}

export const actionSeparatorRule = createRule({
  name: "action-separator",
  severity: "warning",
  description: "Actions must use the `:` separator on the resource path, not a `/` segment.",
  url: getRuleUrl("action-separator"),
  messages: {
    default: paramMessage`"${"segment"}" names an action; append it to the resource path with ":", as in "${"suggestion"}", instead of a "/" segment.`,
  },
  create(context) {
    const report = createReporter(context);
    const { program } = context;
    return {
      operation(op) {
        for (const {
          httpOperation,
          route: { segments, action },
        } of getOperationAnalysis(program).byOperation.get(op) ?? []) {
          const last = segments.at(-1);
          if (action !== undefined || last?.kind !== "static" || !isActionSegment(last.value)) {
            continue;
          }
          report({
            target: httpOperation.operation,
            format: {
              segment: last.value,
              suggestion: `${formatRoute(segments.slice(0, -1))}:${toSnakeCase(last.value)}`,
            },
          });
        }
      },
    };
  },
});
