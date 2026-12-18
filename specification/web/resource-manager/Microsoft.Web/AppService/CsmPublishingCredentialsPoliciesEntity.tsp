import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./Site.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Web;
/**
 * Publishing Credentials Policies parameters.
 */
@singleton("ftp")
@parentResource(Site)
model CsmPublishingCredentialsPoliciesEntity
  is Azure.ResourceManager.ProxyResource<CsmPublishingCredentialsPoliciesEntityProperties> {
  ...ResourceNameParameter<
    Resource = CsmPublishingCredentialsPoliciesEntity,
    KeyName = "basicPublishingCredentialsPolicy",
    SegmentName = "basicPublishingCredentialsPolicies",
    NamePattern = ""
  >;

  /**
   * Kind of resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  kind?: string;
}

@armResourceOperations
interface CsmPublishingCredentialsPoliciesEntityOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,

        /** Name of the app. */
        @path
        @segment("sites")
        @key
        name: string,
      },
      {
        /** undefined */
        @path
        @segment("basicPublishingCredentialsPolicies")
        @key
        ftp: "ftp",
      },
      ResourceName = "WebSiteFtpPublishingCredentialsPolicy"
    > {}

@tag("WebApps")
@armResourceOperations(#{ omitTags: true })
interface CsmPublishingCredentialsPoliciesEntities {
  /**
   * Description for Returns whether FTP is allowed on the site or not.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Returns whether FTP is allowed on the site or not.")
  getFtpAllowed is CsmPublishingCredentialsPoliciesEntityOps.Read<
    CsmPublishingCredentialsPoliciesEntity,
    OverrideErrorType = DefaultErrorResponse
  >;

  /**
   * Description for Updates whether FTP is allowed on the site or not.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-resource-path-for-put" "Back compat: updateFtpAllowed retains the existing App Service PUT path sites/{name}/basicPublishingCredentialsPolicies/ftp."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @summary("Updates whether FTP is allowed on the site or not.")
  updateFtpAllowed is CsmPublishingCredentialsPoliciesEntityOps.CreateOrUpdateSync<
    CsmPublishingCredentialsPoliciesEntity,
    Response = ArmResourceUpdatedResponse<CsmPublishingCredentialsPoliciesEntity>,
    OverrideErrorType = DefaultErrorResponse
  >;

  /**
   * Description for Returns whether Scm basic auth is allowed and whether Ftp is allowed for a given site.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Returns whether Scm basic auth is allowed and whether Ftp is allowed for a given site.")
  @segment("basicPublishingCredentialsPolicies")
  listBasicPublishingCredentialsPolicies is CsmPublishingCredentialsPoliciesEntityOps.List<
    CsmPublishingCredentialsPoliciesEntity,
    Response = ArmResponse<PublishingCredentialsPoliciesCollection>,
    OverrideErrorType = DefaultErrorResponse
  >;
}
@armResourceOperations
interface CsmPublishingCredentialsPoliciesEntityOperationGroupOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,

        /** Name of the app. */
        @path
        @segment("sites")
        @key
        name: string,
      },
      {
        /** undefined */
        @path
        @segment("basicPublishingCredentialsPolicies")
        @key
        scm: "scm",
      },
      ResourceName = "ScmSiteBasicPublishingCredentialsPolicy"
    > {}

@tag("WebApps")
@armResourceOperations(#{ omitTags: true })
interface CsmPublishingCredentialsPoliciesEntityOperationGroup {
  /**
   * Description for Returns whether Scm basic auth is allowed on the site or not.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Returns whether Scm basic auth is allowed on the site or not.")
  getScmAllowed is CsmPublishingCredentialsPoliciesEntityOperationGroupOps.Read<
    CsmPublishingCredentialsPoliciesEntity,
    OverrideErrorType = DefaultErrorResponse
  >;

  /**
   * Description for Updates whether user publishing credentials are allowed on the site or not.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-resource-path-for-put" "Back compat: updateScmAllowed retains the existing App Service PUT path sites/{name}/basicPublishingCredentialsPolicies/scm."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @summary("Updates whether user publishing credentials are allowed on the site or not.")
  updateScmAllowed is CsmPublishingCredentialsPoliciesEntityOperationGroupOps.CreateOrUpdateSync<
    CsmPublishingCredentialsPoliciesEntity,
    Response = ArmResourceUpdatedResponse<CsmPublishingCredentialsPoliciesEntity>,
    OverrideErrorType = DefaultErrorResponse
  >;
}
@armResourceOperations
interface FtpAllowedSlotOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,

        /** Name of the app. */
        @path
        @segment("sites")
        @key
        name: string,

        #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
        @path
        @segment("slots")
        @key
        slot: string,
      },
      {
        #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
        @path
        @segment("basicPublishingCredentialsPolicies")
        @key
        ftp: "ftp",
      },
      ResourceName = "WebSiteSlotFtpPublishingCredentialsPolicy"
    > {}

@tag("WebApps")
@armResourceOperations(#{ omitTags: true })
interface CsmPublishingCredentialsPoliciesEntityFtpAllowedSlot {
  /**
   * Description for Returns whether FTP is allowed on the site or not.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Returns whether FTP is allowed on the site or not.")
  getFtpAllowedSlot is FtpAllowedSlotOps.Read<
    CsmPublishingCredentialsPoliciesEntity,
    OverrideErrorType = DefaultErrorResponse
  >;

  /**
   * Description for Updates whether FTP is allowed on the site or not.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-resource-path-for-put" "Back compat: updateFtpAllowedSlot retains the existing App Service PUT path sites/{name}/slots/{slot}/basicPublishingCredentialsPolicies/ftp."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @summary("Updates whether FTP is allowed on the site or not.")
  updateFtpAllowedSlot is FtpAllowedSlotOps.CreateOrUpdateSync<
    CsmPublishingCredentialsPoliciesEntity,
    Response = ArmResourceUpdatedResponse<CsmPublishingCredentialsPoliciesEntity>,
    OverrideErrorType = DefaultErrorResponse
  >;

  /**
   * Description for Returns whether Scm basic auth is allowed and whether Ftp is allowed for a given site.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Returns whether Scm basic auth is allowed and whether Ftp is allowed for a given site.")
  @segment("basicPublishingCredentialsPolicies")
  listBasicPublishingCredentialsPoliciesSlot is FtpAllowedSlotOps.List<
    CsmPublishingCredentialsPoliciesEntity,
    Response = ArmResponse<PublishingCredentialsPoliciesCollection>,
    OverrideErrorType = DefaultErrorResponse
  >;
}
@armResourceOperations
interface ScmAllowedSlotOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,

        /** Name of the app. */
        @path
        @segment("sites")
        @key
        name: string,

        #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
        @path
        @segment("slots")
        @key
        slot: string,
      },
      {
        /** undefined */
        @path
        @segment("basicPublishingCredentialsPolicies")
        @key
        scm: "scm",
      },
      ResourceName = "ScmSiteSlotBasicPublishingCredentialsPolicy"
    > {}

#suppress "@azure-tools/typespec-azure-resource-manager/no-resource-delete-operation" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@tag("WebApps")
@armResourceOperations(#{ omitTags: true })
interface CsmPublishingCredentialsPoliciesEntityScmAllowedSlot {
  /**
   * Description for Returns whether Scm basic auth is allowed on the site or not.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Returns whether Scm basic auth is allowed on the site or not.")
  getScmAllowedSlot is ScmAllowedSlotOps.Read<
    CsmPublishingCredentialsPoliciesEntity,
    OverrideErrorType = DefaultErrorResponse
  >;

  /**
   * Description for Updates whether user publishing credentials are allowed on the site or not.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-resource-path-for-put" "Back compat: updateScmAllowedSlot retains the existing App Service PUT path sites/{name}/slots/{slot}/basicPublishingCredentialsPolicies/scm."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @summary("Updates whether user publishing credentials are allowed on the site or not.")
  updateScmAllowedSlot is ScmAllowedSlotOps.CreateOrUpdateSync<
    CsmPublishingCredentialsPoliciesEntity,
    Response = ArmResourceUpdatedResponse<CsmPublishingCredentialsPoliciesEntity>,
    OverrideErrorType = DefaultErrorResponse
  >;
}

@@doc(CsmPublishingCredentialsPoliciesEntity.name, "");
@@doc(
  CsmPublishingCredentialsPoliciesEntity.properties,
  "CsmPublishingCredentialsPoliciesEntity resource specific properties"
);
@@doc(
  CsmPublishingCredentialsPoliciesEntities.updateFtpAllowed::parameters.resource,
  ""
);
@@doc(
  CsmPublishingCredentialsPoliciesEntityOperationGroup.updateScmAllowed::parameters.resource,
  ""
);
@@doc(
  CsmPublishingCredentialsPoliciesEntityFtpAllowedSlot.updateFtpAllowedSlot::parameters.resource,
  ""
);
@@doc(
  CsmPublishingCredentialsPoliciesEntityScmAllowedSlot.updateScmAllowedSlot::parameters.resource,
  ""
);
