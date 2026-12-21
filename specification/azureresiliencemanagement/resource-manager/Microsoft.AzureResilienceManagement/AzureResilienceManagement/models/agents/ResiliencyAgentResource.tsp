import "@typespec/rest";
import "@typespec/http";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-resource-manager";

using Azure.ResourceManager;
using Azure.ResourceManager.BaseTypes;
using Azure.ResourceManager.BaseTypes.Agents;
using TypeSpec.Versioning;
using TypeSpec.Http;

@armProviderNamespace("Microsoft.AzureResilienceManagement")
namespace Microsoft.AzureResilienceManagement;

/** A resource-group-scoped resiliency agent. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgent is TrackedResource<ResiliencyAgentProperties> {
  ...ResourceNameParameter<
    ResiliencyAgent,
    KeyName = "resiliencyAgentName",
    SegmentName = "resiliencyAgents",
    NamePattern = "^[A-Za-z0-9][A-Za-z0-9_-]{2,63}$"
  >;
  ...ManagedServiceIdentityProperty;
}

/** The type used for update operations of the resiliency agent. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentUpdate {
  /** Resource tags. */
  ...Azure.ResourceManager.Foundations.ArmTagsProperty;

  /** The managed service identities assigned to this resource. */
  identity?: Azure.ResourceManager.CommonTypes.ManagedServiceIdentity;
}

/**
 * An agent identity (Microsoft Entra Agent ID, preview). Agent identities are service
 * principals used for agent-to-agent and agent-to-API authentication and do not carry
 * their own credentials; token acquisition is delegated to a managed identity on the
 * hosting compute.
 */
@added(Versions.v2027_01_01_preview)
model AgentIdentity {
  /** The object ID of the agent identity service principal in the Microsoft Entra tenant. */
  @visibility(Lifecycle.Read)
  id?: string;

  /** The optional user account ID linked one-to-one to the agent identity. */
  agentsUserAccountId?: string;
}

/** The inline agent definition. The service reports the model identifier, while callers can optionally select a model deployment. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentDefinition {
  /** The resource provider-defined model identifier reported by the service. */
  @visibility(Lifecycle.Read)
  `model`?: string;

  /** An optional resource provider-specific reference to an underlying model deployment. */
  modelDeploymentRef?: string;
}

/** Properties of a resiliency agent resource. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentProperties {
  ...DefaultProvisioningStateProperty;

  /** Azure Resource Manager-managed base type descriptors to which this resource conforms. */
  @visibility(Lifecycle.Read)
  @identifiers(#["baseType"])
  baseTypes?: BaseTypeInfo[];

  /** The friendly display name of the agent. */
  @visibility(Lifecycle.Read)
  displayName?: string;

  /** A description of the agent's purpose. */
  @visibility(Lifecycle.Read)
  description?: string;

  /** The inline agent definition. The appliance reports the definition; callers can supply a model deployment reference, while the model identifier is read-only. */
  definition?: ResiliencyAgentDefinition;

  /** Tool bindings available to the agent. */
  @visibility(Lifecycle.Read)
  @identifiers(#["name"])
  tools?: AgentToolTypeAppliance[];

  /** The Microsoft Entra Agent ID (preview) associated with this agent. Callers can supply this identity. */
  agentIdentity?: AgentIdentity;
}
