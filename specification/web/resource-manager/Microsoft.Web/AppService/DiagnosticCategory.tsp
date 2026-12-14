import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Web;
/**
 * Class representing detector definition
 */
model DiagnosticCategory
  is Azure.ResourceManager.ProxyResource<DiagnosticCategoryProperties> {
  ...ResourceNameParameter<
    Resource = DiagnosticCategory,
    KeyName = "diagnosticCategory",
    SegmentName = "diagnostics",
    NamePattern = ""
  >;

  /**
   * Kind of resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  kind?: string;
}

@armResourceOperations
interface DiagnosticCategoryOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,

        /** Site Name */
        @path
        @segment("sites")
        @key
        siteName: string,
      },
      {
        /** Diagnostic Category */
        @path
        @segment("diagnostics")
        @key
        diagnosticCategory: string,
      },
      ResourceName = "SiteDiagnostic"
    > {}

@tag("Diagnostics")
@armResourceOperations(#{ omitTags: true })
interface DiagnosticCategories {
  /**
   * Description for Get Diagnostics Category
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Diagnostics.getSiteDiagnosticCategory."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Get Diagnostics Category")
  getSiteDiagnosticCategory is DiagnosticCategoryOps.Read<
    DiagnosticCategory,
    OverrideErrorType = DefaultErrorResponse
  >;

  /**
   * Description for Get Diagnostics Categories
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Diagnostics.listSiteDiagnosticCategories."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Get Diagnostics Categories")
  listSiteDiagnosticCategories is DiagnosticCategoryOps.List<
    DiagnosticCategory,
    Response = ArmResponse<DiagnosticCategoryCollection>,
    OverrideErrorType = DefaultErrorResponse
  >;
}
@armResourceOperations
interface DiagnosticCategoryOperationGroupOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,

        /** Site Name */
        @path
        @segment("sites")
        @key
        siteName: string,

        /** Slot Name */
        @path
        @segment("slots")
        @key
        slot: string,
      },
      {
        /** Diagnostic Category */
        @path
        @segment("diagnostics")
        @key
        diagnosticCategory: string,
      },
      ResourceName = "SiteSlotDiagnostic"
    > {}

@tag("Diagnostics")
@armResourceOperations(#{ omitTags: true })
interface DiagnosticCategoryOperationGroup {
  /**
   * Description for Get Diagnostics Category
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Diagnostics.getSiteDiagnosticCategorySlot."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Get Diagnostics Category")
  getSiteDiagnosticCategorySlot is DiagnosticCategoryOperationGroupOps.Read<
    DiagnosticCategory,
    OverrideErrorType = DefaultErrorResponse
  >;

  /**
   * Description for Get Diagnostics Categories
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Diagnostics.listSiteDiagnosticCategoriesSlot."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Get Diagnostics Categories")
  listSiteDiagnosticCategoriesSlot is DiagnosticCategoryOperationGroupOps.List<
    DiagnosticCategory,
    Response = ArmResponse<DiagnosticCategoryCollection>,
    OverrideErrorType = DefaultErrorResponse
  >;
}

@@doc(DiagnosticCategory.name, "Diagnostic Category");
@@doc(
  DiagnosticCategory.properties,
  "DiagnosticCategory resource specific properties"
);
