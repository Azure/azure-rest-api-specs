import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
namespace PolicyInsightsApi;

/**
 * The remediation definition.
 */
model Remediation
  is Azure.ResourceManager.ProxyResource<RemediationProperties> {
  ...ResourceNameParameter<
    Resource = Remediation,
    KeyName = "remediationName",
    SegmentName = "remediations",
    NamePattern = ""
  >;
}

alias RemediationManagementGroupOps = Azure.ResourceManager.Legacy.ExtensionOperations<
  {
    ...ApiVersionParameter;

    /** The namespace for Microsoft Management RP; only "Microsoft.Management" is allowed. */
    #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Legacy decorator required for Python SDK compatibility"
    @path
    @segment("providers")
    @key
    managementGroupsNamespace: ManagementGroupsNamespaceType;

    /** Management group ID. */
    @path
    @segment("managementGroups")
    @key
    managementGroupId: string;
  },
  {
    ...Azure.ResourceManager.Legacy.Provider;
  },
  {
    ...Azure.ResourceManager.Legacy.Provider;

    /** The name of the remediation. */
    @path
    @segment("remediations")
    @key
    remediationName: string;
  },
  ResourceName = "PolicyRemediation"
>;

alias RemediationSubscriptionOps = Azure.ResourceManager.Legacy.ExtensionOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;

    /** the provider namespace */
    @path
    @segment("providers")
    @key
    providerNamespace: "Microsoft.PolicyInsights";
  },
  {},
  {
    /** The name of the remediation. */
    @path
    @segment("remediations")
    @key
    remediationName: string;
  },
  ResourceName = "PolicyRemediation"
>;

alias RemediationResourceGroupOps = Azure.ResourceManager.Legacy.LegacyOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;
    ...Azure.ResourceManager.Legacy.Provider;
  },
  {
    /** The name of the remediation. */
    @path
    @segment("remediations")
    @key
    remediationName: string;
  },
  ResourceName = "PolicyRemediation"
>;

alias RemediationAtResourceOps = Azure.ResourceManager.Legacy.LegacyOperations<
  {
    ...ApiVersionParameter;

    /** Resource ID. */
    @path(#{ allowReserved: true })
    @key
    resourceId: string;

    ...Azure.ResourceManager.Legacy.Provider;
  },
  {
    /** The name of the remediation. */
    @path
    @segment("remediations")
    @key
    remediationName: string;
  },
  ErrorType = ErrorResponse,
  ResourceName = "PolicyRemediation"
>;

@armResourceOperations(#{ omitTags: true })
interface Remediations {
  /**
   * Gets an existing remediation at management group scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  getAtManagementGroup is RemediationManagementGroupOps.Read<
    Remediation,
    ErrorType = ErrorResponse
  >;

  /**
   * Creates or updates a remediation at management group scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  createOrUpdateAtManagementGroup is RemediationManagementGroupOps.CreateOrUpdateSync<
    Remediation,
    Response =
      | ArmResponse<Remediation>
      | (CreatedResponse & Body<Remediation>),
    ErrorType = ErrorResponse
  >;

  /**
   * Deletes an existing remediation at management group scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "Existing DELETE 200 response body is retained for backward compatibility."
  deleteAtManagementGroup is RemediationManagementGroupOps.DeleteSync<
    Remediation,
    Response = ArmResponse<Remediation> | ArmDeletedNoContentResponse,
    ErrorType = ErrorResponse
  >;

  /**
   * Gets all remediations for the management group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  listForManagementGroup is RemediationManagementGroupOps.List<
    Remediation,
    Response = ArmResponse<RemediationListResult>,
    Parameters = {
      /**
       * Maximum number of records to return.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @query("$top")
      @minValue(0)
      Top?: int32;

      /**
       * OData filter expression.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @query("$filter")
      Filter?: string;
    },
    ErrorType = ErrorResponse
  >;

  /**
   * Gets an existing remediation at subscription scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  getAtSubscription is RemediationSubscriptionOps.Read<
    Remediation,
    ErrorType = ErrorResponse
  >;

  /**
   * Creates or updates a remediation at subscription scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  createOrUpdateAtSubscription is RemediationSubscriptionOps.CreateOrUpdateSync<
    Remediation,
    ErrorType = ErrorResponse
  >;

  /**
   * Deletes an existing remediation at subscription scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "Existing DELETE 200 response body is retained for backward compatibility."
  deleteAtSubscription is RemediationSubscriptionOps.DeleteSync<
    Remediation,
    Response = ArmResponse<Remediation> | ArmDeletedNoContentResponse,
    ErrorType = ErrorResponse
  >;

  /**
   * Gets all remediations for the subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  listForSubscription is RemediationSubscriptionOps.List<
    Remediation,
    Response = ArmResponse<RemediationListResult>,
    Parameters = {
      /**
       * Maximum number of records to return.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @query("$top")
      @minValue(0)
      Top?: int32;

      /**
       * OData filter expression.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @query("$filter")
      Filter?: string;
    },
    ErrorType = ErrorResponse
  >;

  /**
   * Gets all deployments for a remediation at subscription scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @list
  @action("listDeployments")
  listDeploymentsAtSubscription is RemediationSubscriptionOps.ActionSync<
    Remediation,
    void,
    ArmResponse<RemediationDeploymentsListResult>,
    Parameters = {
      /**
       * Maximum number of records to return.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listDeploymentsAtSubscription POST contract uses $top in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @query("$top")
      @minValue(0)
      Top?: int32;
    },
    ErrorType = ErrorResponse
  >;

  /**
   * Cancels a remediation at subscription scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @action("cancel")
  cancelAtSubscription is RemediationSubscriptionOps.ActionSync<
    Remediation,
    void,
    ArmResponse<Remediation>,
    ErrorType = ErrorResponse
  >;

  /**
   * Gets an existing remediation at resource group scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  getAtResourceGroup is RemediationResourceGroupOps.Read<
    Remediation,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Creates or updates a remediation at resource group scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  createOrUpdateAtResourceGroup is RemediationResourceGroupOps.CreateOrUpdateSync<
    Remediation,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Deletes an existing remediation at resource group scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "Existing DELETE 200 response body is retained for backward compatibility."
  deleteAtResourceGroup is RemediationResourceGroupOps.DeleteSync<
    Remediation,
    Response = ArmResponse<Remediation> | ArmDeletedNoContentResponse,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Gets all remediations for the subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  listForResourceGroup is RemediationResourceGroupOps.List<
    Remediation,
    Response = ArmResponse<RemediationListResult>,
    Parameters = {
      /**
       * Maximum number of records to return.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @query("$top")
      @minValue(0)
      Top?: int32;

      /**
       * OData filter expression.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @query("$filter")
      Filter?: string;
    },
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Gets all deployments for a remediation at resource group scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @list
  @action("listDeployments")
  listDeploymentsAtResourceGroup is RemediationResourceGroupOps.ActionSync<
    Remediation,
    void,
    ArmResponse<RemediationDeploymentsListResult>,
    Parameters = {
      /**
       * Maximum number of records to return.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listDeploymentsAtResourceGroup POST contract uses $top in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @query("$top")
      @minValue(0)
      Top?: int32;
    },
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Cancels a remediation at resource group scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @action("cancel")
  cancelAtResourceGroup is RemediationResourceGroupOps.ActionSync<
    Remediation,
    void,
    ArmResponse<Remediation>,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Gets an existing remediation at resource scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  getAtResource is RemediationAtResourceOps.Read<
    Remediation,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Creates or updates a remediation at resource scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  createOrUpdateAtResource is RemediationAtResourceOps.CreateOrUpdateAsync<
    Remediation,
    Response = ArmResponse<Remediation> | (CreatedResponse & Body<Remediation>)
  >;

  /**
   * Deletes an existing remediation at individual resource scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "Existing DELETE 200 response body is retained for backward compatibility."
  deleteAtResource is RemediationAtResourceOps.DeleteSync<
    Remediation,
    Response = ArmResponse<Remediation> | ArmDeletedNoContentResponse
  >;

  /**
   * Gets all remediations for a resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  listForResource is RemediationAtResourceOps.List<
    Remediation,
    Response = ArmResponse<RemediationListResult>,
    Parameters = {
      /**
       * Maximum number of records to return.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @query("$top")
      @minValue(0)
      Top?: int32;

      /**
       * OData filter expression.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @query("$filter")
      Filter?: string;
    }
  >;

  /**
   * Gets all deployments for a remediation at resource scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @action("listDeployments")
  @list
  listDeploymentsAtResource is RemediationAtResourceOps.ActionSync<
    Remediation,
    void,
    Response = ArmResponse<RemediationDeploymentsListResult>,
    Parameters = {
      /**
       * Maximum number of records to return.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listDeploymentsAtResource POST contract uses $top in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @query("$top")
      @minValue(0)
      Top?: int32;
    }
  >;

  /**
   * Cancel a remediation at resource scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @action("cancel")
  cancelAtResource is RemediationAtResourceOps.ActionSync<
    Remediation,
    void,
    Response = ArmResponse<Remediation>,
    OverrideErrorType = ErrorResponse
  >;
}

@@doc(Remediation.name, "The name of the remediation.");
@@doc(Remediation.properties, "Properties for the remediation.");
@@doc(
  Remediations.createOrUpdateAtManagementGroup::parameters.resource,
  "The remediation parameters."
);
@@doc(
  Remediations.createOrUpdateAtSubscription::parameters.resource,
  "The remediation parameters."
);
@@doc(
  Remediations.createOrUpdateAtResourceGroup::parameters.resource,
  "The remediation parameters."
);
@@doc(
  Remediations.createOrUpdateAtResource::parameters.resource,
  "The remediation parameters."
);
