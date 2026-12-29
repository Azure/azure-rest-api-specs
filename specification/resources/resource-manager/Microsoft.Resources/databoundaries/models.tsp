import "@typespec/rest";
import "@typespec/http";
import "@azure-tools/typespec-azure-resource-manager";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;
using Azure.ResourceManager.Foundations;

namespace DataBoundariesClient;

/**
 * The intended executor of the operation; as in Resource Based Access Control (RBAC) and audit logs UX. Default value is "user,system"
 */
union Origin {
  string,

  /**
   * A user can perform the operation.
   */
  user: "user",

  /**
   * The system can perform the operation.
   */
  system: "system",

  /**
   * Either a user or the system can perform the operation.
   */
  `user,system`: "user,system",
}

/**
 * Enum. Indicates the action type. "Internal" refers to actions that are for internal only APIs.
 */
union ActionType {
  string,

  /**
   * The action is available only through internal APIs.
   */
  Internal: "Internal",
}

/**
 * The fixed name of the data boundary resource.
 */
union DefaultName {
  string,

  /**
   * The name used in requests for the data boundary resource.
   */
  default: "default",
}

/**
 * The data boundary definition.
 */
union DataBoundary {
  string,

  /**
   * No data boundary has been defined.
   */
  NotDefined: "NotDefined",

  /**
   * The data boundary is global rather than region-specific.
   */
  Global: "Global",

  /**
   * The data boundary is the European Union.
   */
  EU: "EU",
}

/**
 * Denotes the state of provisioning.
 */
union ProvisioningState {
  string,

  /**
   * The service accepted the provisioning request.
   */
  Accepted: "Accepted",

  /**
   * The provisioning operation is in progress.
   */
  Running: "Running",

  /**
   * The service is creating the resource.
   */
  Creating: "Creating",

  /**
   * The provisioning operation was canceled.
   */
  Canceled: "Canceled",

  /**
   * The provisioning operation failed.
   */
  Failed: "Failed",

  /**
   * The provisioning operation completed successfully.
   */
  Succeeded: "Succeeded",

  /**
   * The service is updating the resource.
   */
  Updating: "Updating",
}

/**
 * The type of identity that created the resource.
 */
union CreatedByType {
  string,

  /**
   * A user identity created the resource.
   */
  User: "User",

  /**
   * An application identity created the resource.
   */
  Application: "Application",

  /**
   * A managed identity created the resource.
   */
  ManagedIdentity: "ManagedIdentity",

  /**
   * The request that created the resource authenticated with a key.
   */
  Key: "Key",
}

/**
 * Localized display information for this particular operation.
 */
model OperationDisplay {
  /**
   * The localized friendly form of the resource provider name, e.g. "Microsoft Monitoring Insights" or "Microsoft Compute".
   */
  @visibility(Lifecycle.Read)
  provider?: string;

  /**
   * The localized friendly name of the resource type related to this operation. E.g. "Virtual Machines" or "Job Schedule Collections".
   */
  @visibility(Lifecycle.Read)
  resource?: string;

  /**
   * The concise, localized friendly name for the operation; suitable for dropdowns. E.g. "Create or Update Virtual Machine", "Restart Virtual Machine".
   */
  @visibility(Lifecycle.Read)
  operation?: string;

  /**
   * The short, localized friendly description of the operation; suitable for tool tips and detailed views.
   */
  @visibility(Lifecycle.Read)
  description?: string;
}

/**
 * Data boundary properties
 */
model DataBoundaryProperties {
  /**
   * The data boundary definition.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  dataBoundary?: DataBoundary;

  /**
   * Denotes the state of provisioning.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}
