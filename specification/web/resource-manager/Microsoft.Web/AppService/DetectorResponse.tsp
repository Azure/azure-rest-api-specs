import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./AppServiceEnvironmentResource.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Web;
/**
 * Class representing Response from Detector
 */
@parentResource(AppServiceEnvironmentResource)
model DetectorResponse
  is Azure.ResourceManager.ProxyResource<DetectorResponseProperties> {
  ...ResourceNameParameter<
    Resource = DetectorResponse,
    KeyName = "detectorName",
    SegmentName = "detectors",
    NamePattern = ""
  >;

  /**
   * Kind of resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  kind?: string;
}

@armResourceOperations
interface DetectorResponseOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,

        /** App Service Environment Name */
        @path
        @segment("hostingEnvironments")
        @key
        name: string,
      },
      {
        /** Detector Resource Name */
        @path
        @segment("detectors")
        @key
        detectorName: string,
      },
      ResourceName = "HostingEnvironmentDetector"
    > {}

@tag("Diagnostics")
@armResourceOperations(#{ omitTags: true })
interface DetectorResponses {
  /**
   * Description for Get Hosting Environment Detector Response
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Get Hosting Environment Detector Response")
  getHostingEnvironmentDetectorResponse is DetectorResponseOps.Read<
    DetectorResponse,
    Parameters = {
      /**
       * Start Time
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing DetectorResponses.getHostingEnvironmentDetectorResponse.startTime retains the startTime query parameter for GET operations; preserve wire compatibility."
      @query("startTime")
      startTime?: utcDateTime;

      /**
       * End Time
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing DetectorResponses.getHostingEnvironmentDetectorResponse.endTime retains the endTime query parameter for GET operations; preserve wire compatibility."
      @query("endTime")
      endTime?: utcDateTime;

      /**
       * Time Grain
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing DetectorResponses.getHostingEnvironmentDetectorResponse.timeGrain retains the timeGrain query parameter for GET operations; preserve wire compatibility."
      @pattern("PT[1-9][0-9]+[SMH]")
      @query("timeGrain")
      timeGrain?: string;
    },
    OverrideErrorType = DefaultErrorResponse
  >;

  /**
   * Description for List Hosting Environment Detector Responses
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("List Hosting Environment Detector Responses")
  listHostingEnvironmentDetectorResponses is DetectorResponseOps.List<
    DetectorResponse,
    Response = ArmResponse<DetectorResponseCollection>,
    OverrideErrorType = DefaultErrorResponse
  >;
}
@armResourceOperations
interface DiagnosticOps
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
        /** Detector Resource Name */
        @path
        @segment("detectors")
        @key
        detectorName: string,
      },
      ResourceName = "SiteDetector"
    > {}

@armResourceOperations
interface Diagnostics {
  /**
   * Description for Get site detector response
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Get site detector response")
  getSiteDetectorResponse is DiagnosticOps.Read<
    DetectorResponse,
    Parameters = {
      /**
       * Start Time
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing Diagnostics.getSiteDetectorResponse.startTime retains the startTime query parameter for GET operations; preserve wire compatibility."
      @query("startTime")
      startTime?: utcDateTime;

      /**
       * End Time
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing Diagnostics.getSiteDetectorResponse.endTime retains the endTime query parameter for GET operations; preserve wire compatibility."
      @query("endTime")
      endTime?: utcDateTime;

      /**
       * Time Grain
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing Diagnostics.getSiteDetectorResponse.timeGrain retains the timeGrain query parameter for GET operations; preserve wire compatibility."
      @pattern("PT[1-9][0-9]+[SMH]")
      @query("timeGrain")
      timeGrain?: string;
    },
    OverrideErrorType = DefaultErrorResponse
  >;

  /**
   * Description for List Site Detector Responses
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("List Site Detector Responses")
  listSiteDetectorResponses is DiagnosticOps.List<
    DetectorResponse,
    Response = ArmResponse<DetectorResponseCollection>,
    OverrideErrorType = DefaultErrorResponse
  >;
}
@armResourceOperations
interface DetectorResponseOperationGroupOps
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
        /** Detector Resource Name */
        @path
        @segment("detectors")
        @key
        detectorName: string,
      },
      ResourceName = "SiteSlotDetector"
    > {}

@tag("Diagnostics")
@armResourceOperations(#{ omitTags: true })
interface DetectorResponseOperationGroup {
  /**
   * Description for Get site detector response
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Get site detector response")
  getSiteDetectorResponseSlot is DetectorResponseOperationGroupOps.Read<
    DetectorResponse,
    Parameters = {
      /**
       * Start Time
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing DetectorResponseOperationGroup.getSiteDetectorResponseSlot.startTime retains the startTime query parameter for GET operations; preserve wire compatibility."
      @query("startTime")
      startTime?: utcDateTime;

      /**
       * End Time
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing DetectorResponseOperationGroup.getSiteDetectorResponseSlot.endTime retains the endTime query parameter for GET operations; preserve wire compatibility."
      @query("endTime")
      endTime?: utcDateTime;

      /**
       * Time Grain
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing DetectorResponseOperationGroup.getSiteDetectorResponseSlot.timeGrain retains the timeGrain query parameter for GET operations; preserve wire compatibility."
      @pattern("PT[1-9][0-9]+[SMH]")
      @query("timeGrain")
      timeGrain?: string;
    },
    OverrideErrorType = DefaultErrorResponse
  >;

  /**
   * Description for List Site Detector Responses
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("List Site Detector Responses")
  listSiteDetectorResponsesSlot is DetectorResponseOperationGroupOps.List<
    DetectorResponse,
    Response = ArmResponse<DetectorResponseCollection>,
    OverrideErrorType = DefaultErrorResponse
  >;
}

@@doc(DetectorResponse.name, "Detector Resource Name");
@@doc(
  DetectorResponse.properties,
  "DetectorResponse resource specific properties"
);
