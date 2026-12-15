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

namespace SecureScoreAPI;
/**
 * Secure score item data model
 */
@subscriptionResource
model SecureScoreItem
  is Azure.ResourceManager.ProxyResource<SecureScoreItemProperties> {
  ...ResourceNameParameter<
    Resource = SecureScoreItem,
    KeyName = "secureScoreName",
    SegmentName = "secureScores",
    NamePattern = ""
  >;
}

@armResourceOperations(#{ omitTags: true })
interface SecureScoreItems {
  /**
   * Get secure score for a specific Microsoft Defender for Cloud initiative within your current scope. For the ASC Default initiative, use 'ascScore'.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("Secure Score")
  get is ArmResourceRead<
    SecureScoreItem,
    BaseParameters = Azure.ResourceManager.Foundations.SubscriptionBaseParameters,
    Error = CloudError
  >;

  /**
   * List secure scores for all your Microsoft Defender for Cloud initiatives within your current scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("Secure Score")
  list is ArmResourceListByParent<
    SecureScoreItem,
    BaseParameters = Azure.ResourceManager.Foundations.SubscriptionBaseParameters,
    Response = ArmResponse<SecureScoresList>,
    Error = CloudError
  >;

  /**
   * Get all security controls for a specific initiative within a scope
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation SecureScoreAPI.SecureScoreItems.listBySecureScore and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("Secure Score")
  @list
  @get
  @action("secureScoreControls")
  listBySecureScore is ArmResourceActionSync<
    SecureScoreItem,
    void,
    ArmResponse<SecureScoreControlList>,
    BaseParameters = Azure.ResourceManager.Foundations.SubscriptionBaseParameters,
    Error = CloudError,
    Parameters = {
      /**
       * OData expand. Optional.
       */
      @query("$expand")
      $expand?: ExpandControlsEnum;
    }
  >;
}

@@doc(
  SecureScoreItem.name,
  "The initiative name. For the ASC Default initiative, use 'ascScore' as in the sample request below."
);
@@doc(SecureScoreItem.properties, "Secure score item");
