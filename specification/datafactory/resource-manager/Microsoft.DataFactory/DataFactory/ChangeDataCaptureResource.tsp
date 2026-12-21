import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./Factory.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.DataFactory;
/**
 * Change data capture resource type.
 */
@parentResource(Factory)
model ChangeDataCaptureResource is Azure.ResourceManager.ProxyResource<
  ChangeDataCapture,
  false
> {
  ...ResourceNameParameter<
    Resource = ChangeDataCaptureResource,
    KeyName = "changeDataCaptureName",
    SegmentName = "adfcdcs",
    NamePattern = "^[A-Za-z0-9_][^<>*#.%&:\\\\+?/]*$"
  >;
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  ...Azure.ResourceManager.Legacy.EntityTagProperty;
  ...Record<unknown>;
}

@armResourceOperations(#{ omitTags: true })
interface ChangeDataCaptureResources {
  /**
   * Gets a change data capture.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("changeDataCapture")
  get is ArmResourceRead<
    ChangeDataCaptureResource,
    Parameters = {
      /**
       * ETag of the change data capture entity. Should only be specified for get. If the ETag matches the existing entity tag, or if * was provided, then no content will be returned.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @header
      `If-None-Match`?: string;
    },
    Error = CloudError
  >;

  /**
   * Creates or updates a change data capture resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-model-request-body" "Back compat: Existing createOrUpdate retains its request-body shape; preserve wire compatibility."
  @tag("changeDataCapture")
  createOrUpdate is ArmResourceCreateOrReplaceSync<
    ChangeDataCaptureResource,
    Parameters = {
      /**
       * ETag of the change data capture entity. Should only be specified for update, for which it should match existing entity or can be * for unconditional update.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @header
      `If-Match`?: string;
    },
    Response = ArmResourceUpdatedResponse<ChangeDataCaptureResource>,
    Error = CloudError
  >;

  /**
   * Deletes a change data capture.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("changeDataCapture")
  delete is ArmResourceDeleteSync<
    ChangeDataCaptureResource,
    Error = CloudError
  >;

  /**
   * Lists all resources of type change data capture.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("changeDataCapture")
  listByFactory is ArmResourceListByParent<
    ChangeDataCaptureResource,
    Response = ArmResponse<ChangeDataCaptureListResponse>,
    Error = CloudError
  >;

  /**
   * Starts a change data capture.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: A published ChangeDataCapture_Start POST response is HTTP 200 without a body."
  @tag("changeDataCapture")
  start is ArmResourceActionSync<
    ChangeDataCaptureResource,
    void,
    OkResponse,
    Error = CloudError
  >;

  /**
   * Stops a change data capture.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: A published ChangeDataCapture_Stop POST response is HTTP 200 without a body."
  @tag("changeDataCapture")
  stop is ArmResourceActionSync<
    ChangeDataCaptureResource,
    void,
    OkResponse,
    Error = CloudError
  >;

  /**
   * Gets the current status for the change data capture resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("changeDataCapture")
  @get
  status is ArmResourceActionSync<
    ChangeDataCaptureResource,
    void,
    ArmResponse<ChangeDataCaptureStatusResponse>,
    Error = CloudError
  >;
}

@@maxLength(ChangeDataCaptureResource.name, 260);
@@minLength(ChangeDataCaptureResource.name, 1);
@@doc(ChangeDataCaptureResource.name, "The change data capture name.");
@@doc(
  ChangeDataCaptureResource.properties,
  "Properties of the change data capture."
);
@@doc(
  ChangeDataCaptureResources.createOrUpdate::parameters.resource,
  "Change data capture resource definition."
);
