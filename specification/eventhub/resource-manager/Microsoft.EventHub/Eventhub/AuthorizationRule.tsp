import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./EHNamespace.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.EventHub;
/**
 * Single item in a List or Get AuthorizationRule operation
 */
@parentResource(EHNamespace)
model AuthorizationRule
  is Azure.ResourceManager.ProxyResource<AuthorizationRuleProperties> {
  ...ResourceNameParameter<
    Resource = AuthorizationRule,
    KeyName = "authorizationRuleName",
    SegmentName = "authorizationRules",
    NamePattern = ""
  >;

  /**
   * The geo-location where the resource lives
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "This property is an existing envelope property from the original OpenAPI specification and cannot be changed without breaking compatibility."
  @visibility(Lifecycle.Read)
  location?: string;
}

alias AuthorizationRuleOps = Azure.ResourceManager.Legacy.LegacyOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;
    ...Azure.ResourceManager.Legacy.Provider;

    /** The Namespace name */
    @path
    @segment("namespaces")
    @key
    @minLength(6)
    @maxLength(50)
    @pattern("^[a-zA-Z][a-zA-Z0-9-]{6,50}[a-zA-Z0-9]$")
    namespaceName: string;
  },
  {
    /** The authorization rule name. */
    @path
    @segment("authorizationRules")
    @key
    @minLength(1)
    authorizationRuleName: string;
  }
>;

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published AuthorizationRule tracked resource does not expose a PATCH operation."
@armResourceOperations
interface AuthorizationRules {
  /**
   * Gets an AuthorizationRule for a Namespace by rule name.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  getAuthorizationRule is AuthorizationRuleOps.Read<
    AuthorizationRule,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Creates or updates an AuthorizationRule for a Namespace.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "Existing PUT operation response codes match the original OpenAPI specification. Changing would be a breaking change for existing clients."
  createOrUpdateAuthorizationRule is AuthorizationRuleOps.CreateOrUpdateSync<
    AuthorizationRule,
    Response = ArmResourceUpdatedResponse<AuthorizationRule>,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Deletes an AuthorizationRule for a Namespace.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  deleteAuthorizationRule is AuthorizationRuleOps.DeleteSync<
    AuthorizationRule,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Gets a list of authorization rules for a Namespace.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  listAuthorizationRules is AuthorizationRuleOps.List<
    AuthorizationRule,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Gets the primary and secondary connection strings for the Namespace.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  listKeys is AuthorizationRuleOps.ActionSync<
    AuthorizationRule,
    void,
    ArmResponse<AccessKeys>,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Regenerates the primary or secondary connection strings for the specified Namespace.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  regenerateKeys is AuthorizationRuleOps.ActionSync<
    AuthorizationRule,
    RegenerateAccessKeyParameters,
    ArmResponse<AccessKeys>,
    OverrideErrorType = ErrorResponse
  >;
}
alias DisasterRecoveryConfigOps = Azure.ResourceManager.Legacy.LegacyOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;
    ...Azure.ResourceManager.Legacy.Provider;

    /** The Namespace name */
    @path
    @segment("namespaces")
    @key
    @minLength(6)
    @maxLength(50)
    @pattern("^[a-zA-Z][a-zA-Z0-9-]{6,50}[a-zA-Z0-9]$")
    namespaceName: string;

    /** The Disaster Recovery configuration name */
    @path
    @segment("disasterRecoveryConfigs")
    @key
    @minLength(1)
    @maxLength(50)
    `alias`: string;
  },
  {
    /** The authorization rule name. */
    @path
    @segment("authorizationRules")
    @key
    @minLength(1)
    authorizationRuleName: string;
  }
>;

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published AuthorizationRule tracked resource does not expose a PATCH/PUT operation."
@armResourceOperations
interface DisasterRecoveryConfigs {
  /**
   * Gets an AuthorizationRule for a Namespace by rule name.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  getAuthorizationRule is DisasterRecoveryConfigOps.Read<
    AuthorizationRule,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Gets a list of authorization rules for a Namespace.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  listAuthorizationRules is DisasterRecoveryConfigOps.List<
    AuthorizationRule,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Gets the primary and secondary connection strings for the Namespace.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  listKeys is DisasterRecoveryConfigOps.ActionSync<
    AuthorizationRule,
    void,
    ArmResponse<AccessKeys>,
    OverrideErrorType = ErrorResponse
  >;
}
alias EventHubOps = Azure.ResourceManager.Legacy.LegacyOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;
    ...Azure.ResourceManager.Legacy.Provider;

    /** The Namespace name */
    @path
    @segment("namespaces")
    @key
    @minLength(6)
    @maxLength(50)
    @pattern("^[a-zA-Z][a-zA-Z0-9-]{6,50}[a-zA-Z0-9]$")
    namespaceName: string;

    /** The Event Hub name */
    @path
    @segment("eventhubs")
    @key
    @minLength(1)
    @maxLength(256)
    eventHubName: string;
  },
  {
    /** The authorization rule name. */
    @path
    @segment("authorizationRules")
    @key
    @minLength(1)
    authorizationRuleName: string;
  }
>;

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published AuthorizationRule tracked resource does not expose a PATCH operation."
@armResourceOperations
interface EventHubs {
  /**
   * Gets an AuthorizationRule for an Event Hub by rule name.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  getAuthorizationRule is EventHubOps.Read<
    AuthorizationRule,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Creates or updates an AuthorizationRule for the specified Event Hub. Creation/update of the AuthorizationRule will take a few seconds to take effect.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "Existing PUT operation response codes match the original OpenAPI specification. Changing would be a breaking change for existing clients."
  createOrUpdateAuthorizationRule is EventHubOps.CreateOrUpdateSync<
    AuthorizationRule,
    Response = ArmResourceUpdatedResponse<AuthorizationRule>,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Deletes an Event Hub AuthorizationRule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  deleteAuthorizationRule is EventHubOps.DeleteSync<
    AuthorizationRule,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Gets the authorization rules for an Event Hub.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  listAuthorizationRules is EventHubOps.List<
    AuthorizationRule,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Gets the ACS and SAS connection strings for the Event Hub.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  listKeys is EventHubOps.ActionSync<
    AuthorizationRule,
    void,
    ArmResponse<AccessKeys>,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Regenerates the ACS and SAS connection strings for the Event Hub.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  regenerateKeys is EventHubOps.ActionSync<
    AuthorizationRule,
    RegenerateAccessKeyParameters,
    ArmResponse<AccessKeys>,
    OverrideErrorType = ErrorResponse
  >;
}

@@minLength(AuthorizationRule.name, 1);
@@doc(AuthorizationRule.name, "The authorization rule name.");
@@doc(
  AuthorizationRule.properties,
  "Properties supplied to create or update AuthorizationRule"
);
@@doc(
  AuthorizationRules.createOrUpdateAuthorizationRule::parameters.resource,
  "The shared access AuthorizationRule."
);
@@doc(
  AuthorizationRules.regenerateKeys::parameters.body,
  "Parameters required to regenerate the connection string."
);
@@doc(
  EventHubs.createOrUpdateAuthorizationRule::parameters.resource,
  "The shared access AuthorizationRule."
);
@@doc(
  EventHubs.regenerateKeys::parameters.body,
  "Parameters supplied to regenerate the AuthorizationRule Keys (PrimaryKey/SecondaryKey)."
);
