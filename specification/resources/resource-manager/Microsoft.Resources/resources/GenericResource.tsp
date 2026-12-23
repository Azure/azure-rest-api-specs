import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Resources;

/**
 * Resource information.
 */
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "For backward compatibility"
model GenericResource is Azure.ResourceManager.Legacy.GenericResource<
  unknown,
  true
> {
  /**
   * The plan of the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "For backward compatibility"
  plan?: Plan;

  /**
   * The kind of the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "For backward compatibility"
  @pattern("^[-\\w\\._,\\(\\)]+$")
  kind?: string;

  /**
   * ID of the resource that manages this resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "For backward compatibility"
  managedBy?: string;

  /**
   * The SKU of the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "For backward compatibility"
  sku?: Sku;

  /**
   * The identity of the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "For backward compatibility"
  identity?: Identity;

  /**
   * Resource location
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "For backward compatibility"
  location?: string;

  /**
   * Resource extended location.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "For backward compatibility"
  @visibility(Lifecycle.Read, Lifecycle.Create)
  extendedLocation?: ExtendedLocation;

  /**
   * Resource tags
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "For backward compatibility"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "For backward compatibility"
  tags?: Record<string>;
}

alias genericOps = Azure.ResourceManager.Legacy.RoutedOperations<
  {},
  {
    #suppress "@azure-tools/typespec-azure-core/documentation-required" "Existing parameter from original swagger"
    @path(#{ allowReserved: true }) @key resourceId: string;

    /** The API version to use for this operation. */
    @apiVersion(false)
    @query("api-version")
    apiVersion: string;
  },
  CloudError
>;

@armResourceOperations
interface Resources {
  /**
   * Checks by ID whether a resource exists. This API currently works only for a limited set of Resource providers. In the event that a Resource provider does not implement this API, ARM will respond with a 405. The alternative then is to use the GET API to check for the existence of the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes" "Back compat: Published ARM operation uses legacy response status codes."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "For backward compatibility"
  checkExistenceById is genericOps.CheckExistence<GenericResource>;

  /**
   * Gets a resource by ID.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "For backward compatibility"
  getById is genericOps.Read<GenericResource>;

  /**
   * Create a resource by ID.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/lro-location-header" "For backward compatibility"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "For backward compatibility"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-resource-path-for-put" "Back compat: generic resource creation accepts the complete resource ID as the PUT path."
  createOrUpdateById is genericOps.CreateOrUpdateAsync<
    GenericResource,
    Response =
      | ArmResourceUpdatedResponse<GenericResource>
      | ArmResourceCreatedResponse<
          GenericResource,
          ArmLroLocationHeader<FinalResult = GenericResource> &
            Azure.Core.Foundations.RetryAfterHeader
        >
      | ArmAcceptedResponse
  >;

  /**
   * Update a resource by ID.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "For backward compatibility"
  updateById is genericOps.CustomPatchAsync<GenericResource, GenericResource>;

  /**
   * Deletes a resource by ID.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "For backward compatibility"
  deleteById is genericOps.DeleteWithoutOkAsync<
    GenericResource,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse
  >;
}

alias specificResourcesOps = Azure.ResourceManager.Legacy.LegacyOperations<
  {
    ...SubscriptionIdParameter;

    /**
     * The name of the resource group containing the resource to get. The name is case insensitive.
     */
    @path
    @pattern("^[-\\w\\._\\(\\)]+$")
    @minLength(1)
    @maxLength(90)
    @segment("resourcegroups")
    resourceGroupName: string;

    /** The resource provider of the resource to check. */
    @path
    @segment("providers")
    resourceProviderNamespace: string;

    /** The parent resource identity. */
    @path(#{ allowReserved: true })
    parentResourcePath: string;

    /** The resource type. */
    @path(#{ allowReserved: true })
    resourceType: string;
  },
  {
    /** The name of the resource to check whether it exists. */
    @path
    @key
    resourceName: string;

    /** The API version to use for this operation. */
    @apiVersion(false)
    @query("api-version")
    apiVersion: string;
  },
  CloudError
>;

@armResourceOperations(#{ omitTags: true })
interface SpecificResources {
  /** Checks whether a resource exists. */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes" "Back compat: Published ARM operation uses legacy response status codes."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: published resource group and resource operations use the resourcegroups path segment."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "For backward compatibility"
  @tag("Resources")
  checkExistence is specificResourcesOps.CheckExistence<GenericResource>;

  /**
   * Gets a resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: published resource group and resource operations use the resourcegroups path segment."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "For backward compatibility"
  @tag("Resources")
  get is specificResourcesOps.Read<GenericResource>;

  /**
   * Creates a resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: published resource group and resource operations use the resourcegroups path segment."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "For backward compatibility"
  #suppress "@azure-tools/typespec-azure-resource-manager/lro-location-header" "For backward compatibility"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-resource-path-for-put" "Back compat: generic resource creation accepts the provider and resource type as path parameters."
  @tag("Resources")
  createOrUpdate is specificResourcesOps.CreateOrUpdateAsync<
    GenericResource,
    Response =
      | ArmResourceUpdatedResponse<GenericResource>
      | ArmResourceCreatedResponse<
          GenericResource,
          ArmLroLocationHeader<FinalResult = GenericResource> &
            Azure.Core.Foundations.RetryAfterHeader
        >
      | ArmAcceptedResponse
  >;

  /**
   * Updates a resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: published resource group and resource operations use the resourcegroups path segment."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "For backward compatibility"
  @tag("Resources")
  update is specificResourcesOps.CustomPatchAsync<
    GenericResource,
    GenericResource
  >;

  /**
   * Deletes a resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: published resource group and resource operations use the resourcegroups path segment."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "For backward compatibility"
  @tag("Resources")
  delete is specificResourcesOps.DeleteWithoutOkAsync<
    GenericResource,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse
  >;
}
