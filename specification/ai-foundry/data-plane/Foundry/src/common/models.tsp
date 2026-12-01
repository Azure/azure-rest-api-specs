namespace Azure.AI.ProjectsInternal {
  using Azure.AI.Projects;
  using Azure.Core.Experimental;
  using Azure.Core.Traits;
  using TypeSpec.OpenAPI;
  using TypeSpec.Http;
  using TypeSpec.Versioning;

  @doc("Prompt source — inline text provided by the user. Reusable shape spread into per-context discriminated subtypes.")
  model PromptJobSource {
    ...JobSourceDescription;

    @doc("The source type for this source, which is Prompt.")
    type: "prompt";

    @doc("Inline prompt text (e.g., agent description, policy text, supplementary context).")
    prompt: string;
  }

  @doc("Agent source — references an agent to fetch instructions and metadata from. For prompt agents, fetches the agent's system prompt. For other agent types, fetches available metadata (description, configuration). Add a separate prompt source entry to `sources[]` to provide supplementary text alongside the agent. Reusable shape spread into per-context discriminated subtypes.")
  model AgentJobSource {
    ...JobSourceDescription;

    @doc("The source type for this source, which is Agent.")
    type: "agent";

    @doc("The agent name to fetch instructions from.")
    agent_name: string;

    @doc("The agent version. If not specified, the latest version is used.")
    agent_version?: string;
  }

  @doc("Traces source — conversation traces from Application Insights. Reusable shape spread into per-context discriminated subtypes.")
  model TracesJobSource {
    ...JobSourceDescription;

    @doc("The source type for this source, which is Traces.")
    type: "traces";

    @doc("The unique agent ID used to filter traces. Provide either `agent_id` or `agent_name` — at least one is required.")
    agent_id?: string;

    @doc("The agent name to fetch traces for. Provide either `agent_id` or `agent_name` — at least one is required.")
    agent_name?: string;

    @doc("The agent version. If not specified, traces for ALL versions of the agent are included within the time window.")
    agent_version?: string;

    @doc("Start of the time window (Unix timestamp in seconds) for fetching traces.")
    start_time: FoundryTimestamp;

    @doc("End of the time window (Unix timestamp in seconds). Defaults to current time.")
    end_time?: FoundryTimestamp;
  }

  @doc("Dataset source — reference to a dataset. Reusable shape spread into per-context discriminated subtypes.")
  model DatasetJobSource {
    ...JobSourceDescription;

    @doc("The source type for this source, which is Dataset.")
    type: "dataset";

    @doc("The name of the dataset.")
    name: string;

    @doc("The version of the dataset. If not specified, the latest version is used.")
    version?: string;
  }
}

namespace Azure.AI.Projects {
  using Azure.Core.Experimental;
  using Azure.Core.Traits;
  using TypeSpec.OpenAPI;
  using TypeSpec.Http;
  using TypeSpec.Versioning;

  @doc("Reference to a Foundry Dataset in the current project. Consuming operations define supported Dataset kinds and resolution behavior.")
  model DatasetReference {
    @doc("Dataset name.")
    name: string;

    @doc("Optional Dataset version. Omit to select latest when the consuming operation resolves the reference.")
    version?: string;
  }

  @doc("Reference to a Dataset whose concrete version has already been resolved.")
  model VersionedDatasetReference {
    ...OmitProperties<DatasetReference, "version">;

    @doc("Concrete Dataset version.")
    version: string;
  }

  /** Error response for API failures. */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
  @error
  model ApiErrorResponse {
    error: ApiError;
  }

  #suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
  @@copyProperties(
    OpenAI.Error,
    {
      /** Additional errors that contributed to this failure. */
      details?: OpenAI.Error[],

      /** Additional structured information about the failure. */
      additionalInfo?: Record<unknown>,

      /** Diagnostic information supplied by the service for troubleshooting. */
      debugInfo?: Record<unknown>,
    }
  );

  alias ApiError = OpenAI.Error;

  /** Reasons that an agent or toolbox version cannot be deleted. */
  @removed(Versions.v1)
  union VersionProtectionReason {
    string,

    /** The version is the latest version of the resource. */
    latest: "latest",

    /** The agent version is the latest version that is ready to serve requests. */
    latest_ready: "latest_ready",

    /** An agent endpoint or equivalent serving selector references the version. */
    endpoint_selected: "endpoint_selected",

    /** The toolbox default version references the version. */
    default: "default",
  }

  /** A request to delete an explicit set of versions. */
  @removed(Versions.v1)
  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "The C# name is set to DeleteVersionsContent in the C# Agents client configuration."
  model DeleteVersionsRequest {
    /** The distinct version identifiers to delete. */
    @minItems(1)
    @maxItems(50)
    @Azure.Core.uniqueItems
    versions: string[];
  }

  alias AcceptJsonHeader = {
    @header accept: "application/json";
  };

  /**
   * Optional request header carrying an opaque per-user identity for delegation.
   * When present and the caller has the `agents/endpoints/UserIdentityImpersonation/action` RBAC permission,
   * the service scopes endpoint-scoped data (responses, conversations, sessions) to the
   * supplied user identity instead of the caller's own identity.
   * If the caller has delegation RBAC but does not pass this header, the caller's own identity is used.
   */
  alias UserDelegationHeader = {
    /** Opaque per-user identity string used to scope endpoint-scoped data to a specific end user. The caller must have the `agents/endpoints/UserIdentityImpersonation/action` RBAC permission. */
    @header("x-ms-user-identity") user_identity?: string;
  };

  /**
   * Optional request header carrying an application-owned conversation identifier for Model Router session affinity.
   * Used when the request body does not supply a valid session ID.
   */
  alias SessionAffinityRequestHeader = {
    /** An opaque, application-owned conversation identifier. The value is not returned in the response and must not contain secrets or personally identifiable information. */
    @extension(
      "x-ms-foundry-meta",
      #{
        conditional_previews: #[
          FoundryFeaturesOptInKeys.model_router_controls_v1_preview
        ],
      }
    )
    @header("x-ms-session-id")
    session_id?: string;
  };

  // NOTE: Platform-internal headers (x-agent-foundry-call-id, x-foundry-foundation-token)
  // are NOT part of the public API spec. They are injected by the platform and resolved
  // server-side. If needed for contracts, they should be added in the contracts entry point.

  #suppress "@azure-tools/typespec-azure-core/operation-missing-api-version" "OpenAI-based operations are not conventionally versioned"
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "OpenAI-based operations are definitionally non-standard"
  #suppress "@azure-tools/typespec-azure-core/response-schema-problem" "OpenAI Response schemas can be intentionally combined for documentation clarity"
  #suppress "@azure-tools/typespec-azure-core/no-response-body" "OpenAI response templates may intentionally model empty success responses."
  op OpenAIOperation<
    Params extends Reflection.Model,
    Response,
    ErrorResponse = ApiErrorResponse
  >(...Params): Response | AzureRangeErrorResponse<ErrorResponse>;

  #suppress "@azure-tools/typespec-azure-core/operation-missing-api-version" "OpenAI-based operations are not conventionally versioned"
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "OpenAI-based operations are definitionally non-standard"
  op OpenAIOperationWithPreview<
    AreaPreviewLabel extends FoundryFeaturesOptInKeys,
    Params extends Reflection.Model,
    Response,
    ErrorResponse = ApiErrorResponse
  >(...WithConditionalFoundryPreviewHeader<AreaPreviewLabel>, ...Params):
    | Response
    | AzureRangeErrorResponse<ErrorResponse>;

  alias AssetBase = {
    @doc("Asset ID, a unique identifier for the asset")
    @visibility(Lifecycle.Read)
    id?: string;

    @doc("The name of the resource")
    @visibility(Lifecycle.Read)
    @key
    name: string;

    @doc("The version of the resource")
    @visibility(Lifecycle.Read)
    version: string;

    @doc("The asset description text.")
    @visibility(Lifecycle.Create, Lifecycle.Update)
    description?: string;

    @doc("Tag dictionary. Tags can be added, removed, and updated.")
    @visibility(Lifecycle.Create, Lifecycle.Update)
    tags?: Record<string>;
  };

  alias ResourceCreatedResponse<T extends TypeSpec.Reflection.Model> = TypeSpec.Http.Response<201> &
    T;

  alias MetadataPropertyForRequest = {
    /**
     * Set of 16 key-value pairs that can be attached to an object. This can be
     * useful for storing additional information about the object in a structured
     * format, and querying for objects via API or the dashboard.
     *
     * Keys are strings with a maximum length of 64 characters. Values are strings
     * with a maximum length of 512 characters.
     */
    @extension("x-oaiTypeLabel", "map")
    metadata?: Record<string>;
  };
  alias MetadataPropertyForResponse = {
    /**
     * Set of 16 key-value pairs that can be attached to an object. This can be
     * useful for storing additional information about the object in a structured
     * format, and querying for objects via API or the dashboard.
     *
     * Keys are strings with a maximum length of 64 characters. Values are strings
     * with a maximum length of 512 characters.
     */
    @extension("x-oaiTypeLabel", "map")
    metadata: Record<string> | null;
  };

  alias SseResponseOf<T> = {
    @header("Content-Type") contentType: "text/event-stream";
    @body responseBody: T;
  };

  // ============================================================================
  // Shared Job Sources
  //
  // Source types shared across job types (evaluator generation, data generation,
  // and future job types such as optimization). Placed in common to avoid
  // duplication across job-specific model files.
  // ============================================================================

  // Common properties shared across all job source types. Spread into per-context
  // source variants alongside a context-specific discriminated base (e.g.,
  // `EvaluatorGenerationJobSource`). Modeled as an `alias` (not a `model`) since
  // it is a single-property fragment used purely for spreading — declaring a
  // named model adds no value over inlining the property.
  alias JobSourceDescription = {
    @doc("Optional description of what this source represents — helps the pipeline interpret its content (e.g., 'Company refund policy document' or 'Describes the agent's core capabilities').")
    description?: string;
  };

  alias PromptJobSource = Azure.AI.ProjectsInternal.PromptJobSource;

  alias AgentJobSource = Azure.AI.ProjectsInternal.AgentJobSource;

  alias TracesJobSource = Azure.AI.ProjectsInternal.TracesJobSource;

  alias DatasetJobSource = Azure.AI.ProjectsInternal.DatasetJobSource;

  /**
   * User security context contains several parameters that describe the application itself, and the end user that interacts with the application. These fields assist your security operations teams to investigate and mitigate security incidents by providing a comprehensive approach to protecting your AI applications. [Learn more](https://aka.ms/TP4AI/Documentation/EndUserContext) about protecting AI applications using Microsoft Defender for Cloud.
   */
  model AzureUserSecurityContext {
    /** The name of the application. Sensitive personal information should not be included in this field. */
    application_name?: string;

    /** This identifier is the Microsoft Entra ID (formerly Azure Active Directory) user object ID used to authenticate end-users within the generative AI application. Sensitive personal information should not be included in this field. */
    end_user_id?: string;

    /** The Microsoft 365 tenant ID the end user belongs to. It's required when the generative AI application is multitenant. */
    end_user_tenant_id?: string;

    /** Captures the original client's IP address. */
    source_ip?: string;
  }
}
