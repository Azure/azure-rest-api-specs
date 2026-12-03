import "@typespec/http";
import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@azure-tools/typespec-liftr-base";

using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.Core;
using Azure.ResourceManager;
using LiftrBase;

/* Contoso.Nova Resource Provider management API. */
#suppress "@azure-tools/typespec-azure-core/casing-style" "Contoso.Nova is the established product name"
@armProviderNamespace
@service(#{ title: "Contoso.Nova management service" })
@versioned(Contoso.Nova.Versions)
namespace Contoso.Nova {
  interface Operations extends Azure.ResourceManager.Operations {}

  /** The available API versions. */
  enum Versions {
    /** 2026-12-03-preview version */
    @armCommonTypesVersion(Azure.ResourceManager.CommonTypes.Versions.v5)
    @useDependency(LiftrBase.Versions.v3_preview)
    v2026_12_03_preview: "2026-12-03-preview",
  }

  @doc("Partner's specific Properties")
  model PartnerProperties {
    @pattern("^[a-zA-Z0-9_\\-.:\\/ ]*$")
    @maxLength(200)
    @doc("Description of the Organization's purpose")
    description?: string;
  }

  /** These properties will be sent to your endpoints registered with the Azure Native Integration platform during CRUD on resource.
   * BaseResourceProperties contains Marketplace, useDetail related properties*/
  @doc("Properties specific to Organization")
  model OrganizationProperties is BaseResourceProperties {
    @doc("partner properties")
    partnerProperties?: PartnerProperties;

    @doc("Single sign-on properties")
    singleSignOnProperties?: SingleSignOnPropertiesV2;
  }

  model OrganizationResource
    is Azure.ResourceManager.TrackedResource<OrganizationProperties> {
    @key("organizationname")
    @pattern("^[a-zA-Z0-9][a-zA-Z0-9_\\-.: ]*$")
    @segment("organizations")
    @minLength(1)
    @maxLength(50)
    @doc("Name of the Organization resource")
    @path
    name: string;

    ...Azure.ResourceManager.ManagedServiceIdentityProperty;
  }

  /**
   * The type used for update operations of the Organization Resource.
   */
  model OrganizationResourceUpdate {
    ...Azure.ResourceManager.Foundations.ArmTagsProperty;

    /** Updatable managed service identity */
    ...Azure.ResourceManager.ManagedServiceIdentityProperty;
  }

  @armResourceOperations
  interface Organizations {
    get is ArmResourceRead<OrganizationResource>;
    createOrUpdate is ArmResourceCreateOrReplaceAsync<OrganizationResource>;
    @patch(#{ implicitOptionality: true })
    update is ArmCustomPatchAsync<
      OrganizationResource,
      OrganizationResourceUpdate
    >;
    delete is ArmResourceDeleteWithoutOkAsync<OrganizationResource>;
    @list
    listByResourceGroup is ArmResourceListByParent<OrganizationResource>;
    @list
    listBySubscription is ArmListBySubscription<OrganizationResource>;
  }
}
