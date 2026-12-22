import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "../Common/main.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using Common;

namespace MdeOnboardingAPI;
/**
 * The resource of the configuration or data needed to onboard the machine to MDE
 */
@singleton("default")
@subscriptionResource
model MdeOnboardingData
  is Azure.ResourceManager.ProxyResource<MdeOnboardingDataProperties> {
  ...ResourceNameParameter<
    Resource = MdeOnboardingData,
    KeyName = "mdeOnboarding",
    SegmentName = "mdeOnboardings",
    NamePattern = ""
  >;
}

@armResourceOperations(#{ omitTags: true })
interface MdeOnboardings {
  /**
   * The default configuration or data needed to onboard the machine to MDE
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("MdeOnboarding")
  get is ArmResourceRead<
    MdeOnboardingData,
    BaseParameters = Azure.ResourceManager.Foundations.SubscriptionBaseParameters,
    Error = CloudError
  >;

  /**
   * The configuration or data needed to onboard the machine to MDE
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("MdeOnboarding")
  list is Azure.ResourceManager.Legacy.ArmListSinglePageByParent<
    MdeOnboardingData,
    BaseParameters = Azure.ResourceManager.Foundations.SubscriptionBaseParameters,
    Response = ArmResponse<MdeOnboardingDataList>,
    Error = CloudError
  >;
}

@@doc(MdeOnboardingData.name, "");
@@doc(
  MdeOnboardingData.properties,
  "Properties of the MDE configuration or data parameter needed to onboard the machine to MDE"
);
