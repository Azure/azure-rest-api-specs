import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace AutoScaleApi;
/**
 * The autoscale setting resource.
 */
model AutoscaleSettingResource is Azure.ResourceManager.TrackedResource<
  AutoscaleSetting,
  false
> {
  ...ResourceNameParameter<
    Resource = AutoscaleSettingResource,
    KeyName = "autoscaleSettingName",
    SegmentName = "autoscalesettings",
    NamePattern = ""
  >;
  ...Azure.ResourceManager.ManagedServiceIdentityProperty;
}

@armResourceOperations(#{ omitTags: true })
interface AutoscaleSettingResources {
  /**
   * Gets an autoscale setting
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses AutoscaleErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: this published Monitor operation uses the resourcegroups path segment."
  @tag("AutoscaleSettings")
  get is ArmResourceRead<
    AutoscaleSettingResource,
    Error = AutoscaleErrorResponse
  >;

  /**
   * Creates or updates an autoscale setting.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses AutoscaleErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: this published Monitor operation uses the resourcegroups path segment."
  @tag("AutoscaleSettings")
  createOrUpdate is ArmResourceCreateOrReplaceSync<
    AutoscaleSettingResource,
    Error = AutoscaleErrorResponse
  >;

  /**
   * Updates an existing AutoscaleSettingsResource. To update other fields use the CreateOrUpdate method.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses AutoscaleErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: this published Monitor operation uses the resourcegroups path segment."
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchSync<
    AutoscaleSettingResource,
    PatchModel = AutoscaleSettingResourcePatch,
    Error = AutoscaleErrorResponse
  >;

  /**
   * Deletes and autoscale setting
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses AutoscaleErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: this published Monitor operation uses the resourcegroups path segment."
  @tag("AutoscaleSettings")
  delete is ArmResourceDeleteSync<
    AutoscaleSettingResource,
    Error = AutoscaleErrorResponse
  >;

  /**
   * Lists the autoscale settings for a resource group
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses AutoscaleErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: this published Monitor operation uses the resourcegroups path segment."
  @tag("AutoscaleSettings")
  listByResourceGroup is ArmResourceListByParent<
    AutoscaleSettingResource,
    Response = ArmResponse<AutoscaleSettingResourceCollection>,
    Error = AutoscaleErrorResponse
  >;

  /**
   * Lists the autoscale settings for a subscription
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses AutoscaleErrorResponse for its error response."
  @tag("AutoscaleSettings")
  listBySubscription is ArmListBySubscription<
    AutoscaleSettingResource,
    Response = ArmResponse<AutoscaleSettingResourceCollection>,
    Error = AutoscaleErrorResponse
  >;

  /**
   * get predictive autoscale metric future data
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses AutoscaleErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: this published Monitor operation uses the resourcegroups path segment."
  @get
  @action("predictiveMetrics")
  @tag("Metrics")
  predictiveMetricGet is ArmResourceActionSync<
    AutoscaleSettingResource,
    void,
    ArmResponse<PredictiveResponse>,
    Parameters = {
      /**
       * The timespan of the query. It is a string with the following format 'startDateTime_ISO/endDateTime_ISO'.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing timespan query parameter in the operation contract."
      @query("timespan")
      timespan: string;

      /**
       * The interval (i.e. timegrain) of the query.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing interval query parameter in the operation contract."
      @query("interval")
      interval: duration;

      /**
       * Metric namespace to query metric definitions for.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing metricNamespace query parameter in the operation contract."
      @query("metricNamespace")
      metricNamespace: string;

      /**
       * The names of the metrics (comma separated) to retrieve. Special case: If a metricname itself has a comma in it then use %2 to indicate it. Eg: 'Metric,Name1' should be **'Metric%2Name1'**
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing metricName query parameter in the operation contract."
      @query("metricName")
      metricName: string;

      /**
       * The list of aggregation types (comma separated) to retrieve.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing aggregation query parameter in the operation contract."
      @query("aggregation")
      aggregation: string;
    },
    Error = AutoscaleErrorResponse
  >;
}

@@doc(AutoscaleSettingResource.name, "The autoscale setting name.");
@@doc(
  AutoscaleSettingResource.properties,
  "The autoscale setting of the resource."
);
@@added(AutoscaleSettingResource.identity, Versions.v2025_09_01_preview);
@@doc(
  AutoscaleSettingResource.identity,
  "The managed service identities assigned to this resource. Only user-assigned identities are supported; 'SystemAssigned' and 'SystemAssigned,UserAssigned' are rejected. At most one user-assigned managed identity may be assigned to an autoscale setting. To remove the assigned identity, send 'type' as 'None'."
);
@@doc(
  AutoscaleSettingResources.createOrUpdate::parameters.resource,
  "Parameters supplied to the operation."
);
@@doc(
  AutoscaleSettingResources.update::parameters.properties,
  "Parameters supplied to the operation."
);
