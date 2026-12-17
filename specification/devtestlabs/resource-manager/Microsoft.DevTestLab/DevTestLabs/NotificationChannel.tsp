import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.Rest;

namespace Microsoft.DevTestLab;
/**
 * A notification.
 */
@parentResource(Lab)
model NotificationChannel is Azure.ResourceManager.ProxyResource<
  NotificationChannelProperties,
  false
> {
  ...ResourceNameParameter<
    Resource = NotificationChannel,
    KeyName = "notificationChannelName",
    SegmentName = "notificationchannels",
    NamePattern = ""
  >;
  ...Azure.ResourceManager.Foundations.ArmTagsProperty;

  /**
   * The geo-location where the resource lives
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "Day 0 Property"
  @visibility(Lifecycle.Create, Lifecycle.Read)
  location?: string;
}

@armResourceOperations
interface NotificationChannels {
  /**
   * Get notification channel.
   */
  get is ArmResourceRead<
    NotificationChannel,
    Parameters = {
      /**
       * Specify the $expand query. Example: 'properties($select=webHookUrl)'
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing NotificationChannels.get.$expand retains the $expand query parameter for GET operations; preserve wire compatibility."
      @query("$expand")
      $expand?: string;
    }
  >;

  /**
   * Create or replace an existing notification channel.
   */
  createOrUpdate is ArmResourceCreateOrReplaceSync<NotificationChannel>;

  /**
   * Allows modifying tags of notification channels. All other properties will be ignored.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-patch" "Already contains tags"
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchSync<
    NotificationChannel,
    PatchModel = NotificationChannelFragment
  >;

  /**
   * Delete notification channel.
   */
  delete is ArmResourceDeleteSync<NotificationChannel>;

  /**
   * List notification channels in a given lab.
   */
  list is ArmResourceListByParent<
    NotificationChannel,
    Parameters = {
      /**
       * Specify the $expand query. Example: 'properties($select=webHookUrl)'
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $expand query parameter in the operation contract."
      @query("$expand")
      $expand?: string;

      /**
       * The filter to apply to the operation. Example: '$filter=contains(name,'myName')
       */
      @query("$filter")
      $filter?: string;

      /**
       * The maximum number of resources to return from the operation. Example: '$top=10'
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @query("$top")
      $top?: int32;

      /**
       * The ordering expression for the results, using OData notation. Example: '$orderby=name desc'
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $orderby query parameter in the operation contract."
      @query("$orderby")
      $orderby?: string;
    },
    Response = ArmResponse<NotificationChannelList>
  >;

  /**
   * Send notification to provided channel.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: A published NotificationChannels_Notify POST response is HTTP 200 without a body."
  notify is ArmResourceActionSync<
    NotificationChannel,
    NotifyParameters,
    OkResponse
  >;
}

@@doc(NotificationChannel.name, "The name of the notification channel.");
@@doc(NotificationChannel.properties, "The properties of the resource.");
@@doc(
  NotificationChannels.createOrUpdate::parameters.resource,
  "A notification."
);
@@doc(NotificationChannels.update::parameters.properties, "A notification.");
@@doc(
  NotificationChannels.notify::parameters.body,
  "Properties for generating a Notification."
);
