import { createRule, paramMessage } from "@typespec/compiler";
import { classifyJobOperation, jobTemplateDisplayNames, jobTemplates } from "./jobs.ts";
import {
  createReporter,
  defaultExcludeOptions,
  derivesFromModelTemplate,
  excludeOptionSchema,
  findTemplateInLineage,
  getFoundryHttpOperations,
  getRuleUrl,
  getTemplateArgument,
} from "./utils.ts";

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
  defaultOptions: defaultExcludeOptions,
  optionSchema: excludeOptionSchema,
  create(context) {
    const report = createReporter(context);
    return {
      exit(program) {
        for (const httpOperation of getFoundryHttpOperations(program)) {
          const job = classifyJobOperation(httpOperation);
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
