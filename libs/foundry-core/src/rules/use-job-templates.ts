import { createRule, paramMessage } from "@typespec/compiler";
import { jobTemplateDisplayNames, jobTemplates } from "./jobs.ts";
import { createReporter, getRuleUrl } from "./rule-helpers.ts";
import {
  derivesFromModelTemplate,
  findTemplateInLineage,
  getTemplateArgument,
} from "./templates.ts";
import { getOperationAnalysis } from "./operation-analysis.ts";

export const useJobTemplatesRule = createRule({
  name: "use-job-templates",
  severity: "warning",
  description:
    "Job lifecycle operations must use the Foundry job templates, and job models must be JobLike.",
  url: getRuleUrl("use-job-templates"),
  messages: {
    template: paramMessage`Define this job ${"kind"} operation with ${"template"} instead of a hand-written operation.`,
    jobLike: paramMessage`Define job model "${"model"}" with "is JobLike<TResult, TInputs>" so that it uses the shared job status lifecycle.`,
  },
  create(context) {
    const report = createReporter(context);
    const { program } = context;
    return {
      operation(op) {
        for (const { job } of getOperationAnalysis(program).byOperation.get(op) ?? []) {
          if (job === undefined) continue;
          const template = findTemplateInLineage(job.operation, jobTemplates[job.kind]);
          if (template === undefined) {
            report({
              messageId: "template",
              target: job.operation,
              format: { kind: job.kind, template: jobTemplateDisplayNames[job.kind] },
            });
            continue;
          }
          const jobModel = getTemplateArgument(template, "TJob");
          if (
            jobModel?.kind === "Model" &&
            jobModel.name !== "" &&
            !derivesFromModelTemplate(jobModel, "JobLike")
          ) {
            report({ messageId: "jobLike", target: jobModel, format: { model: jobModel.name } });
          }
        }
      },
    };
  },
});
