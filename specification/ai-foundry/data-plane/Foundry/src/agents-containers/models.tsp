import "../common/models.tsp";
import "../agents/models.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;
using Azure.Core;

#suppress "@azure-tools/typespec-azure-core/friendly-name" "Explicit names preserve existing preview schemas after moving v1-unreachable types outside the service namespace."
namespace Azure.AI.ProjectsInternal {
  using Azure.AI.Projects;

  #suppress "@azure-tools/typespec-foundry-core/extensible-output-union" "Back compat: Existing closed union; adding a string variant would change generated SDK types."
  @friendlyName("AgentContainerOperationStatus")
  @doc("Status of the container operation for a specific version of an agent.")
  @extension(
    "x-ms-foundry-meta",
    #{
      required_previews: #[
        AgentDefinitionOptInKeys.container_agents_v1_preview
      ],
    }
  )
  union AgentContainerOperationStatus {
    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("The container operation is not started.")
    NotStarted: "NotStarted",

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("The container operation is in progress.")
    InProgress: "InProgress",

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("The container operation has succeeded.")
    Succeeded: "Succeeded",

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("The container operation has failed.")
    Failed: "Failed",
  }

  @friendlyName("AgentContainerStatus")
  @doc("Status of the container of a specific version of an agent.")
  @extension(
    "x-ms-foundry-meta",
    #{
      required_previews: #[
        AgentDefinitionOptInKeys.container_agents_v1_preview
      ],
    }
  )
  union AgentContainerStatus {
    string,

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("The container is starting.")
    Starting: "Starting",

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("The container is running.")
    Running: "Running",

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("The container is stopping.")
    Stopping: "Stopping",

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("The container is stopped.")
    Stopped: "Stopped",

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("The container has failed.")
    Failed: "Failed",

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("The container is deleting.")
    Deleting: "Deleting",

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("The container is deleted.")
    Deleted: "Deleted",

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("The container is updating.")
    Updating: "Updating",
  }

  @friendlyName("AgentContainerOperationError")
  @doc("The error details of the container operation, if any.")
  @extension(
    "x-ms-foundry-meta",
    #{
      required_previews: #[
        AgentDefinitionOptInKeys.container_agents_v1_preview
      ],
    }
  )
  model AgentContainerOperationError {
    @doc("The error code of the container operation.")
    code: string;

    @doc("The error type of the container operation.")
    type: string;

    @doc("The error message of the container operation.")
    message: string;
  }

  @friendlyName("AgentContainerOperationObject")
  @doc("The container operation for a specific version of an agent.")
  @extension(
    "x-ms-foundry-meta",
    #{
      required_previews: #[
        AgentDefinitionOptInKeys.container_agents_v1_preview
      ],
    }
  )
  model AgentContainerOperationObject {
    @doc("The ID of the container operation. This id is a globally unique identifier.")
    id: string;

    @doc("The ID of the agent.")
    agent_id: string;

    @doc("The ID of the agent version.")
    agent_version_id: string;

    @doc("The status of the container operation.")
    status: AgentContainerOperationStatus;

    @doc("The error of the container operation, if any.")
    error?: AgentContainerOperationError;

    @doc("The container of the specific version of an agent.")
    container?: AgentContainerObject;
  }

  @friendlyName("AgentContainerObject")
  @doc("The details of the container of a specific version of an agent.")
  @extension(
    "x-ms-foundry-meta",
    #{
      required_previews: #[
        AgentDefinitionOptInKeys.container_agents_v1_preview
      ],
    }
  )
  model AgentContainerObject {
    #suppress "@azure-tools/typespec-foundry-core/no-object-marker" "Back compat: Existing object property; removing it would break clients."
    @doc("The object type, which is always 'agent.container'.")
    @visibility(Lifecycle.Read)
    object: AgentObjectType.agentContainer;

    @doc("The identifier of the container.")
    @visibility(Lifecycle.Read)
    id?: string;

    @doc("The status of the container of a specific version of an agent.")
    @visibility(Lifecycle.Read)
    status: AgentContainerStatus;

    @doc("The maximum number of replicas for the container. Default is 1.")
    @example(10)
    max_replicas?: int32;

    @doc("The minimum number of replicas for the container. Default is 1.")
    @example(1)
    min_replicas?: int32;

    @doc("The error message if the container failed to operate, if any.")
    @visibility(Lifecycle.Read)
    error_message?: string;

    #suppress "@azure-tools/typespec-foundry-core/use-foundry-timestamp" "Back compat: Existing date-time wire format; changing it to Unix seconds would break clients."
    @doc("The creation time of the container.")
    @visibility(Lifecycle.Read)
    created_at: utcDateTime;

    #suppress "@azure-tools/typespec-foundry-core/use-foundry-timestamp" "Back compat: Existing date-time wire format; changing it to Unix seconds would break clients."
    @doc("The last update time of the container.")
    @visibility(Lifecycle.Read)
    updated_at: utcDateTime;

    @doc("The detailed container information.")
    @visibility(Lifecycle.Read)
    container?: ContainerDetails;
  }

  @friendlyName("ContainerReplica")
  @doc("Information about a container replica.")
  @extension(
    "x-ms-foundry-meta",
    #{
      required_previews: #[
        AgentDefinitionOptInKeys.container_agents_v1_preview
      ],
    }
  )
  model ContainerReplica {
    @doc("The name of the replica.")
    name: string;

    @doc("The state of the replica.")
    state: string;

    @doc("The container state of the replica.")
    container_state: string;
  }

  @friendlyName("ContainerDetails")
  @doc("Detailed information about the container.")
  @extension(
    "x-ms-foundry-meta",
    #{
      required_previews: #[
        AgentDefinitionOptInKeys.container_agents_v1_preview
      ],
    }
  )
  model ContainerDetails {
    @doc("The provisioning state of the container.")
    provisioning_state: string;

    @doc("The provisioning error of the container, if any.")
    provisioning_error?: string;

    @doc("The state of the container.")
    state: string;

    @doc("The health state of the container.")
    health_state: string;

    @doc("The list of replicas in the container.")
    replicas: ContainerReplica[];

    #suppress "@azure-tools/typespec-foundry-core/use-foundry-timestamp" "Back compat: Existing date-time wire format; changing it to Unix seconds would break clients."
    @doc("The last update time of the container.")
    updated_on: utcDateTime;
  }

  @extension(
    "x-ms-foundry-meta",
    #{
      required_previews: #[
        AgentDefinitionOptInKeys.container_agents_v1_preview
      ],
    }
  )
  model AcceptedAgentContainerOperation {
    @statusCode
    code: 202;

    @pollingLocation
    @header("Operation-Location")
    location: url;

    @body
    body: AgentContainerOperationObject;
  }
}

namespace Azure.AI.Projects {
  alias AgentContainerOperationStatus = Azure.AI.ProjectsInternal.AgentContainerOperationStatus;

  alias AgentContainerStatus = Azure.AI.ProjectsInternal.AgentContainerStatus;

  alias AgentContainerOperationError = Azure.AI.ProjectsInternal.AgentContainerOperationError;

  alias AgentContainerOperationObject = Azure.AI.ProjectsInternal.AgentContainerOperationObject;

  alias AgentContainerObject = Azure.AI.ProjectsInternal.AgentContainerObject;

  alias ContainerReplica = Azure.AI.ProjectsInternal.ContainerReplica;

  alias ContainerDetails = Azure.AI.ProjectsInternal.ContainerDetails;

  alias AcceptedAgentContainerOperation = Azure.AI.ProjectsInternal.AcceptedAgentContainerOperation;
}
