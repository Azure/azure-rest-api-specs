import { createRule } from "@typespec/compiler";
import { createReporter, getRuleUrl } from "./rule-helpers.ts";
import { findTemplateInLineage, type TemplateReference } from "./templates.ts";
import { getOperationAnalysis } from "./operation-analysis.ts";

/** Every approved Foundry operation template, including preview and job templates, uses these. */
const dataPlaneOperation: TemplateReference = {
  names: ["FoundryDataPlaneOperation"],
  qualifiedNames: ["Microsoft.Foundry.Core.Foundations.Operation"],
};

export const useDataPlaneOperationRule = createRule({
  name: "use-data-plane-operation",
  severity: "warning",
  description:
    "Data-plane operations must be built from FoundryDataPlaneOperation or one of its preview or job variants.",
  url: getRuleUrl("use-data-plane-operation"),
  messages: {
    default:
      "Define this operation with FoundryDataPlaneOperation, FoundryDataPlanePreviewOperation, FoundryDataPlaneRequiredPreviewOperation or a job template instead of a raw HTTP operation.",
  },
  create(context) {
    const report = createReporter(context);
    const { program } = context;
    return {
      operation(op) {
        for (const { httpOperation } of getOperationAnalysis(program).byOperation.get(op) ?? []) {
          const operation = httpOperation.operation;
          if (findTemplateInLineage(operation, dataPlaneOperation) === undefined) {
            report({ target: operation });
          }
        }
      },
    };
  },
});
