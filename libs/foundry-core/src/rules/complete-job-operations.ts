import { createRule, paramMessage } from "@typespec/compiler";
import { type JobLifecycleOperation, type JobOperationKind } from "./jobs.ts";
import { createReporter, getRuleUrl } from "./rule-helpers.ts";
import { getOperationAnalysis } from "./operation-analysis.ts";

const requiredOperations: JobOperationKind[] = ["get", "list", "cancel", "delete"];

export const completeJobOperationsRule = createRule({
  name: "complete-job-operations",
  severity: "warning",
  description:
    "A job collection with a create operation must also expose the standard get, list, cancel and delete operations.",
  url: getRuleUrl("complete-job-operations"),
  messages: {
    default: paramMessage`Job collection "${"collection"}" is missing the standard ${"missing"} operation(s); include all five job operations unless a documented reason applies.`,
  },
  create(context) {
    const report = createReporter(context);
    return {
      exit(program) {
        const collections = new Map<string, JobLifecycleOperation[]>();
        for (const { job } of getOperationAnalysis(program).project) {
          if (job === undefined) continue;
          const operations = collections.get(job.collection) ?? [];
          operations.push(job);
          collections.set(job.collection, operations);
        }
        for (const [collection, operations] of collections) {
          const kinds = new Set(operations.map((operation) => operation.kind));
          const missing = requiredOperations.filter((kind) => !kinds.has(kind));
          if (missing.length === 0) continue;
          for (const { kind, operation } of operations) {
            if (kind !== "create") continue;
            report({ target: operation, format: { collection, missing: missing.join(", ") } });
          }
        }
      },
    };
  },
});
