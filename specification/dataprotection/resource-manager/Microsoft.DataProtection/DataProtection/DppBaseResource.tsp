import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";

import "./ResourceGuardResource.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.OpenAPI;

namespace Microsoft.DataProtection;

/**
 * Base resource under Microsoft.DataProtection provider namespace
 */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-core/no-private-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-resource-manager/no-empty-model" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@parentResource(ResourceGuardResource)
@Http.Private.includeInapplicableMetadataInPayload(false)
model DppBaseResource extends Foundations.ProxyResource {
  ...ResourceNameParameter<
    Resource = DppBaseResource,
    KeyName = "requestName",
    NamePattern = ""
  >;
}

@armResourceOperations
interface DppBaseResourceOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,
        ...KeysOf<ResourceNameParameter<
          Resource = ResourceGuardResource,
          KeyName = "resourceGuardsName",
          SegmentName = "resourceGuards",
          NamePattern = ""
        >>,
      },
      KeysOf<ResourceNameParameter<
        Resource = DppBaseResource,
        KeyName = "requestName",
        SegmentName = "disableSoftDeleteRequests",
        NamePattern = ""
      >>
    > {}

@armResourceOperations
interface ResourceGuardOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,
        ...KeysOf<ResourceNameParameter<
          Resource = ResourceGuardResource,
          KeyName = "resourceGuardsName",
          SegmentName = "resourceGuards",
          NamePattern = ""
        >>,
      },
      KeysOf<ResourceNameParameter<
        Resource = DppBaseResource,
        KeyName = "requestName",
        SegmentName = "deleteResourceGuardProxyRequests",
        NamePattern = ""
      >>
    > {}

@armResourceOperations
interface ResourceGuards {
  /**
   * Returns collection of operation request objects for a critical operation protected by the given ResourceGuard resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method ResourceGuards.getDefaultDeleteResourceGuardProxyRequestsObject; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  getDefaultDeleteResourceGuardProxyRequestsObject is ResourceGuardOps.Read<
    Resource = DppBaseResource,
    OverrideErrorType = CloudError
  >;

  /**
   * Returns collection of operation request objects for a critical operation protected by the given ResourceGuard resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method ResourceGuards.getDeleteResourceGuardProxyRequestsObjects; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @segment("deleteResourceGuardProxyRequests")
  getDeleteResourceGuardProxyRequestsObjects is ResourceGuardOps.List<
    DppBaseResource,
    Response = ArmResponse<DppBaseResourceList>,
    OverrideErrorType = CloudError
  >;
}
#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations
interface DppBaseResourceGetBackupSecurityPINOperationGroupOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,
        ...KeysOf<ResourceNameParameter<
          Resource = ResourceGuardResource,
          KeyName = "resourceGuardsName",
          SegmentName = "resourceGuards",
          NamePattern = ""
        >>,
      },
      KeysOf<ResourceNameParameter<
        Resource = DppBaseResource,
        KeyName = "requestName",
        SegmentName = "getBackupSecurityPINRequests",
        NamePattern = ""
      >>
    > {}

@armResourceOperations
interface DppBaseResourceDeleteProtectedItemOperationGroupOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,
        ...KeysOf<ResourceNameParameter<
          Resource = ResourceGuardResource,
          KeyName = "resourceGuardsName",
          SegmentName = "resourceGuards",
          NamePattern = ""
        >>,
      },
      KeysOf<ResourceNameParameter<
        Resource = DppBaseResource,
        KeyName = "requestName",
        SegmentName = "deleteProtectedItemRequests",
        NamePattern = ""
      >>
    > {}

@armResourceOperations
interface DppBaseResourceUpdateProtectionPolicyOperationGroupOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,
        ...KeysOf<ResourceNameParameter<
          Resource = ResourceGuardResource,
          KeyName = "resourceGuardsName",
          SegmentName = "resourceGuards",
          NamePattern = ""
        >>,
      },
      KeysOf<ResourceNameParameter<
        Resource = DppBaseResource,
        KeyName = "requestName",
        SegmentName = "updateProtectionPolicyRequests",
        NamePattern = ""
      >>
    > {}

@armResourceOperations
interface DppBaseResourceUpdateProtectedItemOperationGroupOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,
        ...KeysOf<ResourceNameParameter<
          Resource = ResourceGuardResource,
          KeyName = "resourceGuardsName",
          SegmentName = "resourceGuards",
          NamePattern = ""
        >>,
      },
      KeysOf<ResourceNameParameter<
        Resource = DppBaseResource,
        KeyName = "requestName",
        SegmentName = "updateProtectedItemRequests",
        NamePattern = ""
      >>
    > {}

@armResourceOperations
interface DppBaseResourceOperationGroup {
  /**
   * Returns collection of operation request objects for a critical operation protected by the given ResourceGuard resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  getDefaultDisableSoftDeleteRequestsObject is DppBaseResourceOps.Read<
    Resource = DppBaseResource,
    OverrideErrorType = CloudError
  >;

  /**
   * Returns collection of operation request objects for a critical operation protected by the given ResourceGuard resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @segment("disableSoftDeleteRequests")
  getDisableSoftDeleteRequestsObjects is DppBaseResourceOps.List<
    DppBaseResource,
    Response = ArmResponse<DppBaseResourceList>,
    OverrideErrorType = CloudError
  >;
  /**
   * Returns collection of operation request objects for a critical operation protected by the given ResourceGuard resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  getDefaultUpdateProtectedItemRequestsObject is DppBaseResourceUpdateProtectedItemOperationGroupOps.Read<
    Resource = DppBaseResource,
    OverrideErrorType = CloudError
  >;

  /**
   * Returns collection of operation request objects for a critical operation protected by the given ResourceGuard resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @segment("updateProtectedItemRequests")
  getUpdateProtectedItemRequestsObjects is DppBaseResourceUpdateProtectedItemOperationGroupOps.List<
    DppBaseResource,
    Response = ArmResponse<DppBaseResourceList>,
    OverrideErrorType = CloudError
  >;

  /**
   * Returns collection of operation request objects for a critical operation protected by the given ResourceGuard resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  getDefaultUpdateProtectionPolicyRequestsObject is DppBaseResourceUpdateProtectionPolicyOperationGroupOps.Read<
    Resource = DppBaseResource,
    OverrideErrorType = CloudError
  >;

  /**
   * Returns collection of operation request objects for a critical operation protected by the given ResourceGuard resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @segment("updateProtectionPolicyRequests")
  getUpdateProtectionPolicyRequestsObjects is DppBaseResourceUpdateProtectionPolicyOperationGroupOps.List<
    DppBaseResource,
    Response = ArmResponse<DppBaseResourceList>,
    OverrideErrorType = CloudError
  >;

  /**
   * Returns collection of operation request objects for a critical operation protected by the given ResourceGuard resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  getDefaultDeleteProtectedItemRequestsObject is DppBaseResourceDeleteProtectedItemOperationGroupOps.Read<
    Resource = DppBaseResource,
    OverrideErrorType = CloudError
  >;

  /**
   * Returns collection of operation request objects for a critical operation protected by the given ResourceGuard resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @segment("deleteProtectedItemRequests")
  getDeleteProtectedItemRequestsObjects is DppBaseResourceDeleteProtectedItemOperationGroupOps.List<
    DppBaseResource,
    Response = ArmResponse<DppBaseResourceList>,
    OverrideErrorType = CloudError
  >;

  /**
   * Returns collection of operation request objects for a critical operation protected by the given ResourceGuard resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  getDefaultBackupSecurityPINRequestsObject is DppBaseResourceGetBackupSecurityPINOperationGroupOps.Read<
    Resource = DppBaseResource,
    OverrideErrorType = CloudError
  >;

  /**
   * Returns collection of operation request objects for a critical operation protected by the given ResourceGuard resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @segment("getBackupSecurityPINRequests")
  getBackupSecurityPINRequestsObjects is DppBaseResourceGetBackupSecurityPINOperationGroupOps.List<
    DppBaseResource,
    Response = ArmResponse<DppBaseResourceList>,
    OverrideErrorType = CloudError
  >;
}

@@doc(DppBaseResource.name, "");
