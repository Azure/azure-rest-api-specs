import type { Operation } from "@typespec/compiler";
import type { HttpOperation } from "@typespec/http";
import type { ParsedRoute } from "./routes.ts";
import { type TemplateReference } from "./templates.ts";

export type JobOperationKind = "create" | "get" | "list" | "cancel" | "delete";

export interface JobLifecycleOperation {
  kind: JobOperationKind;
  operation: Operation;
  /** Route up to and including the job collection, with parameter names normalized. */
  collection: string;
}

const standardOperations = "Microsoft.Foundry.Core.StandardOperations";

/** Approved Foundry job templates for each lifecycle operation. */
export const jobTemplates: Record<JobOperationKind, TemplateReference> = {
  create: {
    names: ["postJob", "postJobPreview", "putJob", "putJobPreview"],
    qualifiedNames: [`${standardOperations}.PostJob`, `${standardOperations}.PostJobPreview`],
  },
  get: {
    names: ["queryJobStatus", "queryJobStatusPreview"],
    qualifiedNames: [
      `${standardOperations}.QueryJobStatus`,
      `${standardOperations}.QueryJobStatusPreview`,
    ],
  },
  list: {
    names: ["listJobs", "listJobsPreview"],
    qualifiedNames: [`${standardOperations}.ListJobs`, `${standardOperations}.ListJobsPreview`],
  },
  cancel: {
    names: ["cancelJob", "cancelJobPreview"],
    qualifiedNames: [`${standardOperations}.CancelJob`, `${standardOperations}.CancelJobPreview`],
  },
  delete: {
    names: ["deleteJob", "deleteJobPreview"],
    qualifiedNames: [`${standardOperations}.DeleteJob`, `${standardOperations}.DeleteJobPreview`],
  },
};

/** Template names shown in diagnostics for each lifecycle operation. */
export const jobTemplateDisplayNames: Record<JobOperationKind, string> = {
  create: "postJob, or putJob for a named job (or their preview variants)",
  get: "queryJobStatus (or queryJobStatusPreview)",
  list: "listJobs (or listJobsPreview)",
  cancel: "cancelJob (or cancelJobPreview)",
  delete: "deleteJob (or deleteJobPreview)",
};

const jobCollectionPattern = /^(?:[a-z0-9]+_)*jobs$/i;

/**
 * Classifies an operation on a `*_jobs` collection as one of the five standard job lifecycle
 * operations, based on its verb and route shape. Other job sub-resources and actions return
 * undefined.
 */
export function classifyJobOperation(
  httpOperation: HttpOperation,
  { segments, action }: ParsedRoute,
): JobLifecycleOperation | undefined {
  let index = -1;
  segments.forEach((segment, i) => {
    if (segment.kind === "static" && jobCollectionPattern.test(segment.value)) index = i;
  });
  if (index < 0) return undefined;
  const collection = segments
    .slice(0, index + 1)
    .map((segment) => (segment.kind === "static" ? segment.value : "{}"))
    .join("/");
  const rest = segments.slice(index + 1);
  const verb = httpOperation.verb;
  let kind: JobOperationKind | undefined;
  if (rest.length === 0 && action === undefined) {
    kind = verb === "post" ? "create" : verb === "get" ? "list" : undefined;
  } else if (rest.length === 1 && rest[0].kind === "parameter") {
    if (action === undefined) {
      kind =
        verb === "get"
          ? "get"
          : verb === "delete"
            ? "delete"
            : verb === "put"
              ? "create"
              : undefined;
    } else if (action === "cancel" && verb === "post") {
      kind = "cancel";
    }
  }
  return kind === undefined
    ? undefined
    : { kind, operation: httpOperation.operation, collection: `/${collection}` };
}
