import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./VirtualResource.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.SecurityInsights;
/**
 * Threat intelligence information object.
 */
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@discriminator("kind")
@parentResource(ThreatIntelligenceMain)
model ThreatIntelligenceInformation
  is Azure.ResourceManager.Legacy.DiscriminatedProxyResource<ThreatIntelligenceResourceInnerKind> {
  ...ResourceNameParameter<
    Resource = ThreatIntelligenceInformation,
    KeyName = "name",
    SegmentName = "indicators",
    NamePattern = ""
  >;

  /**
   * Etag of the azure resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  etag?: string;
}

@armResourceOperations(#{ omitTags: true })
interface ThreatIntelligenceInformationOperations {
  /**
   * View a threat intelligence indicator by name.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("ThreatIntelligence")
  get is Extension.Read<
    OperationalInsights,
    ThreatIntelligenceInformation,
    Error = CloudError,
    OverrideResourceName = "SecurityInsightsThreatIntelligenceIndicator"
  >;

  /**
   * Update a threat Intelligence indicator.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published PUT operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("ThreatIntelligence")
  create is Extension.CreateOrReplaceSync<
    OperationalInsights,
    ThreatIntelligenceIndicatorModel,
    Response =
      | ArmResourceUpdatedResponse<ThreatIntelligenceInformation>
      | ArmResourceCreatedSyncResponse<ThreatIntelligenceInformation>,
    Error = CloudError,
    OverrideResourceName = "SecurityInsightsThreatIntelligenceIndicator"
  >;

  /**
   * Delete a threat intelligence indicator.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published DELETE operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("ThreatIntelligence")
  delete is Extension.DeleteSync<
    OperationalInsights,
    ThreatIntelligenceInformation,
    Error = CloudError,
    OverrideResourceName = "SecurityInsightsThreatIntelligenceIndicator"
  >;

  /**
   * Get all threat intelligence indicators.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("ThreatIntelligence")
  list is Extension.ListByTarget<
    OperationalInsights,
    ThreatIntelligenceInformation,
    Parameters = {
      /**
       * Filters the results, based on a Boolean condition. Optional.
       */
      @query("$filter")
      $filter?: string;

      /**
       * Returns only the first n results. Optional.
       */
      @query("$top")
      $top?: int32;

      /**
       * Skiptoken is only used if a previous operation returned a partial result. If a previous response contains a nextLink element, the value of the nextLink element will include a skiptoken parameter that specifies a starting point to use for subsequent calls. Optional.
       */
      @query("$skipToken")
      $skipToken?: string;

      /**
       * Sorts the results. Optional.
       */
      @query("$orderby")
      $orderby?: string;
    },
    Response = ArmResponse<ThreatIntelligenceInformationList>,
    Error = CloudError,
    OverrideResourceName = "SecurityInsightsThreatIntelligenceIndicator"
  >;

  /**
   * Append tags to a threat intelligence indicator.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published POST operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("ThreatIntelligence")
  appendTags is Extension.ActionSync<
    OperationalInsights,
    ThreatIntelligenceInformation,
    ThreatIntelligenceAppendTags,
    OkResponse,
    Error = CloudError,
    OverrideResourceName = "SecurityInsightsThreatIntelligenceIndicator"
  >;

  /**
   * Replace tags added to a threat intelligence indicator.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published POST operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("ThreatIntelligence")
  replaceTags is Extension.ActionSync<
    OperationalInsights,
    ThreatIntelligenceInformation,
    ThreatIntelligenceIndicatorModel,
    ArmResponse<ThreatIntelligenceInformation>,
    Error = CloudError,
    OverrideResourceName = "SecurityInsightsThreatIntelligenceIndicator"
  >;
}

@@doc(
  ThreatIntelligenceInformation.name,
  "Threat intelligence indicator name field."
);
@@doc(
  ThreatIntelligenceInformationOperations.create::parameters.resource,
  "Properties of threat intelligence indicators to create and update."
);
@@doc(
  ThreatIntelligenceInformationOperations.appendTags::parameters.body,
  "The threat intelligence append tags request body"
);
@@doc(
  ThreatIntelligenceInformationOperations.replaceTags::parameters.body,
  "Tags in the threat intelligence indicator to be replaced."
);
