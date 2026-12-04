import "../lib/main.tsp";

using TypeSpec.Http;
using Microsoft.Foundry.Core;

/** A sample with nested job paths, required previews, and asynchronous action responses. */
@service(#{ title: "Specialized Jobs Sample" })
namespace SpecializedJobsSample;

@error
model JobError {
  message: string;
}

model JobResult {
  value: string;
}

model Job is JobLike<JobError, JobResult>;

alias NestedJobParameters = {
  @path owner: string;
  @path name: string;
};

alias CreateParameters = {
  ...NestedJobParameters;
  @body payload: Job;
};

alias AcceptedResponse = Response<202> & {
  @header("Operation-Location") operationLocation: string;
};

alias RequiredPreview = WithRequiredFoundryPreviewHeader<"Jobs=V1Preview">;

interface Jobs {
  @route("/owners/{owner}/jobs/{name}")
  create is StandardOperations.PutJob<
    Job,
    JobError,
    CreateParameters,
    JobCreatedResponse<Job>
  >;

  @route("/owners/{owner}/preview-jobs/{name}")
  createPreview is StandardOperations.PutJobPreview<
    RequiredPreview,
    Job,
    JobError,
    CreateParameters,
    JobCreatedResponse<Job>
  >;

  @route("/owners/{owner}/jobs/{name}:submit")
  submit is StandardOperations.PostJob<
    Job,
    JobError,
    CreateParameters,
    JobCreatedResponse<Job>
  >;

  @route("/owners/{owner}/preview-jobs/{name}:submit")
  submitPreview is StandardOperations.PostJobPreview<
    RequiredPreview,
    Job,
    JobError,
    CreateParameters,
    JobCreatedResponse<Job>
  >;

  @route("/owners/{owner}/jobs/{name}")
  get is StandardOperations.QueryJobStatus<Job, JobError, NestedJobParameters>;

  @route("/owners/{owner}/preview-jobs/{name}")
  getPreview is StandardOperations.QueryJobStatusPreview<
    RequiredPreview,
    Job,
    JobError,
    NestedJobParameters
  >;

  @route("/owners/{owner}/jobs/{name}:cancel")
  cancel is StandardOperations.CancelJob<
    Job,
    JobError,
    NestedJobParameters,
    AcceptedResponse
  >;

  @route("/owners/{owner}/preview-jobs/{name}:cancel")
  cancelPreview is StandardOperations.CancelJobPreview<
    RequiredPreview,
    Job,
    JobError,
    NestedJobParameters,
    AcceptedResponse
  >;

  @route("/owners/{owner}/jobs/{name}")
  delete is StandardOperations.DeleteJob<
    JobError,
    NestedJobParameters,
    AcceptedResponse
  >;

  @route("/owners/{owner}/preview-jobs/{name}")
  deletePreview is StandardOperations.DeleteJobPreview<
    RequiredPreview,
    JobError,
    NestedJobParameters,
    AcceptedResponse
  >;
}
