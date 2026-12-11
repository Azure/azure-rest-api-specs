import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Microsoft.App;
/**
 * Configuration to setup App Resiliency
 */
@removed(Versions.v2026_01_01)
@added(Versions.v2026_03_02_preview)
@removed(Versions.v2026_07_01)
model AppResiliency
  is Azure.ResourceManager.ProxyResource<AppResiliencyProperties> {
  ...ResourceNameParameter<
    Resource = AppResiliency,
    KeyName = "name",
    SegmentName = "resiliencyPolicies",
    NamePattern = "^[-\\w\\._\\(\\)]+$"
  >;
}

alias AppResiliencyOps = Azure.ResourceManager.Legacy.LegacyOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;
    ...Azure.ResourceManager.Legacy.Provider;

    /** Name of the Container App. */
    @path
    @segment("containerApps")
    @key
    @pattern("^[-\\w\\._\\(\\)]+$")
    appName: string;
  },
  {
    /** Name of the resiliency policy. */
    @path
    @segment("resiliencyPolicies")
    @key
    @pattern("^[-\\w\\._\\(\\)]+$")
    name: string;
  },
  ErrorType = DefaultErrorResponse
>;

@removed(Versions.v2026_01_01)
@added(Versions.v2026_03_02_preview)
@removed(Versions.v2026_07_01)
@armResourceOperations
@tag("AppResiliency")
interface AppResiliencies {
  /**
   * Get container app resiliency policy.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Get an application's resiliency policy.")
  get is AppResiliencyOps.Read<AppResiliency>;

  /**
   * Create or update container app resiliency policy.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Create or update an application's resiliency policy.")
  createOrUpdate is AppResiliencyOps.CreateOrUpdateSync<AppResiliency>;

  /**
   * Update container app resiliency policy.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @patch(#{ implicitOptionality: false })
  @summary("Update an application's resiliency policy.")
  update is AppResiliencyOps.CustomPatchSync<
    AppResiliency,
    PatchModel = AppResiliency
  >;

  /**
   * Delete container app resiliency policy.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Delete an application's resiliency policy.")
  delete is AppResiliencyOps.DeleteSync<AppResiliency>;

  /**
   * List container app resiliency policies.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("List an application's resiliency policies.")
  list is AppResiliencyOps.List<
    AppResiliency,
    Response = ArmResponse<AppResiliencyCollection>
  >;
}

@@doc(AppResiliency.name, "Name of the resiliency policy.");
@@doc(AppResiliency.properties, "App Resiliency resource specific properties");
@@doc(
  AppResiliencies.createOrUpdate::parameters.resource,
  "The resiliency policy to create or update."
);
@@doc(
  AppResiliencies.update::parameters.properties,
  "The resiliency policy to update."
);
