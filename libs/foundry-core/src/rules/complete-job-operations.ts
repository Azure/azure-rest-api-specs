import { createRule, paramMessage } from "@typespec/compiler";
import { classifyJobOperation, type JobLifecycleOperation, type JobOperationKind } from "./jobs.ts";
import {
  createReporter,
  defaultExcludeOptions,
  excludeOptionSchema,
  getFoundryHttpOperations,
  getRuleUrl,
} from "./utils.ts";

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
  defaultOptions: defaultExcludeOptions,
  optionSchema: excludeOptionSchema,
  create(context) {
    const report = createReporter(context);
    return {
      exit(program) {
        const collections = new Map<string, JobLifecycleOperation[]>();
        for (const httpOperation of getFoundryHttpOperations(program)) {
          const job = classifyJobOperation(httpOperation);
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
