import "./models.tsp";

using TypeSpec.Http;

using Azure.Core;

namespace Azure.AI.Projects;

#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "OpenAI-based operations are definitionally non-standard"
@tag("AgentOptimizationJobs")
interface AgentOptimizationJobs {
  /**
   * Creates an optimization job and returns the queued job. Honors `Operation-Id` for idempotent retry. Clients poll the URL in `Operation-Location` by using the get operation.
   */
  @summary("Create an agent optimization job")
  @route("agent_optimization_jobs")
  @pollingOperation(AgentOptimizationJobs.get)
  create is postJob<AgentOptimizationJob>;

  /**
   * Estimates validation-set rows, per-stage model call volumes, and cost bands without submitting the job.
   */
  @summary("Estimate an agent optimization job")
  @route("agent_optimization_jobs:estimate")
  estimate is FoundryDataPlaneOperation<
    {
      /** The inputs to estimate against. */
      @body inputs: AgentOptimizationEstimateInputs;
    },
    AgentOptimizationEstimateResult
  >;

  /**
   * Retrieves an optimization job by its identifier.
   */
  @summary("Get an agent optimization job")
  @route("agent_optimization_jobs/{jobId}")
  get is queryJobStatus<AgentOptimizationJob>;

  /**
   * Downloads a declared file as a binary stream. The path must match a file descriptor returned by the service. When candidate_id is omitted, the request is scoped to the job.
   */
  @summary("Download an agent optimization job file")
  @route("agent_optimization_jobs/{jobId}/files")
  @get
  downloadFile is FoundryDataPlaneOperation<
    {
      /** The ID of the parent optimization job. */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @path jobId: string;

      /** The candidate that owns the file. Omit to request a job-level file. */
      @query candidate_id?: string;

      /** The file path returned in the file descriptor. */
      @query path: string;
    },
    bytes
  >;

  /**
   * Lists optimization jobs with cursor pagination and optional status or agent name filters.
   */
  @summary("List agent optimization jobs")
  @route("agent_optimization_jobs")
  list is listJobs<
    AgentOptimizationJob,
    {
      @doc("Filter to jobs in this lifecycle state.")
      @query
      status?: JobStatus;

      @doc("Filter to jobs targeting this agent name.")
      @query
      agent_name?: string;
    }
  >;

  /**
   * Requests cancellation of a running or queued job. Returns 409 Conflict if the job is already in a terminal state.
   */
  @summary("Cancel an agent optimization job")
  @route("agent_optimization_jobs/{jobId}:cancel")
  cancel is cancelJob<AgentOptimizationJob>;

  /**
   * Cancels active work, then deletes the job and its candidate artifacts.
   */
  @summary("Delete an agent optimization job")
  @route("agent_optimization_jobs/{jobId}")
  delete is deleteJob<AgentOptimizationJob>;
}

// ---------------------------------------------------------------------------
// Candidate sub-resource operations
// ---------------------------------------------------------------------------

#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "OpenAI-based operations are definitionally non-standard"
@tag("AgentOptimizationJobs")
interface AgentOptimizationJobCandidates {
  /**
   * Lists candidates for the given optimization job with cursor pagination. Agent optimization can include the original baseline and multiple generated candidates; prompt and skill optimization generate a single candidate. Evaluated skill jobs also expose the original baseline for reporting through the existing evaluation field; the baseline is not a generated alternative. A generated skill candidate contains zero or more skill outcomes, not one candidate per skill. Each `output.mutations` item identifies a changed attribute by `type`; mutation `value` fields are omitted unless the client passes `expand=mutations`.
   */
  @summary("List candidates for an agent optimization job")
  @route("agent_optimization_jobs/{jobId}/candidates")
  @list
  listCandidates is FoundryDataPlaneOperation<
    {
      /** The ID of the parent optimization job. */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @path jobId: string;

      /** Comma-separated list of expand keys. Pass `mutations` to populate mutation `value` fields; omit to receive mutation items containing only `type`. Additional expand keys may be added in future previews. */
      @query(#{ explode: false })
      expand?: AgentOptimizationCandidateExpand[];

      ...AgentOptimizationCandidatePageQueryParameters;
    },
    AgentsPagedResult<AgentOptimizationCandidate>
  >;

  /**
   * Retrieves a single candidate. Mutation values are always included. Skill optimization detail includes independent skill results, resolved context, and the persisted execution snapshot when available; these detail fields are omitted from candidate lists.
   */
  @summary("Get a candidate for an agent optimization job")
  @route("agent_optimization_jobs/{jobId}/candidates/{candidateId}")
  getCandidate is FoundryDataPlaneOperation<
    {
      /** The ID of the parent optimization job. */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @path jobId: string;

      /** The candidate identifier. */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @path candidateId: string;
    },
    AgentOptimizationCandidate
  >;

  /**
   * Promotes a supported completed candidate to the Foundry agent stored in the parent job's target configuration. A skill-optimization candidate must be the evaluated learned candidate for a supported Prompt or Managed target; baseline, unevaluated, agentless, and unsupported-runtime skill candidates cannot be promoted. Skill promotion releases the exact evaluated candidate configuration without regenerating skills. Prompt-agent promotion creates a new agent version. Hosted-agent promotion currently records promotion metadata without deploying a new hosted-agent version.
   */
  @summary("Promote a candidate for an agent optimization job")
  @route("agent_optimization_jobs/{jobId}/candidates/{candidateId}:promote")
  @post
  promoteCandidate is FoundryDataPlaneOperation<
    {
      /** The ID of the parent optimization job. */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @path jobId: string;

      /** The candidate identifier. */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @path candidateId: string;
    },
    AgentOptimizationCandidate
  >;
}

alias AgentOptimizationCandidatePageQueryParameters = {
  ...PageLimitQueryParameter;

  /** Sort order by the candidate `started_at` timestamp. */
  @query order?: PageOrder;

  /** Candidate-ID cursor identifying the last item from the previous page. */
  @query @continuationToken after?: string;

  /** Candidate-ID cursor identifying the first item from the following page. */
  @query before?: string;
};
