import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./AppServiceCertificateOrder.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.CertificateRegistration;
/**
 * Class representing Response from Detector
 */
@parentResource(AppServiceCertificateOrder)
model DetectorResponse
  is Azure.ResourceManager.ProxyResource<DetectorResponseProperties> {
  ...ResourceNameParameter<
    Resource = DetectorResponse,
    KeyName = "detectorName",
    SegmentName = "detectors",
    NamePattern = ""
  >;

  /**
   * Kind of resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  kind?: string;
}

alias GetAppServiceCertificateOrderDetectorParameters = {
  /**
   * The start time for detector response.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing GetAppServiceCertificateOrderDetectorParameters.startTime retains the startTime query parameter for GET operations; preserve wire compatibility."
  @query("startTime")
  startTime?: utcDateTime;

  /**
   * The end time for the detector response.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing GetAppServiceCertificateOrderDetectorParameters.endTime retains the endTime query parameter for GET operations; preserve wire compatibility."
  @query("endTime")
  endTime?: utcDateTime;

  /**
   * The time grain for the detector response.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing GetAppServiceCertificateOrderDetectorParameters.timeGrain retains the timeGrain query parameter for GET operations; preserve wire compatibility."
  @pattern("PT[1-9][0-9]+[SMH]")
  @query("timeGrain")
  timeGrain?: string;
};

@armResourceOperations
interface CertificateOrdersDiagnostics {
  /**
   * Description for Microsoft.CertificateRegistration call to get a detector response from App Lens.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published certificate diagnostics operation uses DefaultErrorResponse."
  getAppServiceCertificateOrderDetectorResponse is ArmResourceRead<
    DetectorResponse,
    Parameters = {
      ...GetAppServiceCertificateOrderDetectorParameters;
    },
    Error = DefaultErrorResponse
  >;

  /**
   * Description for Microsoft.CertificateRegistration to get the list of detectors for this RP.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published certificate diagnostics operation uses DefaultErrorResponse."
  listAppServiceCertificateOrderDetectorResponse is ArmResourceListByParent<
    DetectorResponse,
    Response = ArmResponse<DetectorResponseCollection>,
    Error = DefaultErrorResponse
  >;
}

@@doc(DetectorResponse.name, "The detector name which needs to be run.");
@@doc(
  DetectorResponse.properties,
  "DetectorResponse resource specific properties"
);
@@summary(
  CertificateOrdersDiagnostics.listAppServiceCertificateOrderDetectorResponse,
  "Microsoft.CertificateRegistration to get the list of detectors for this RP."
);
@@summary(
  CertificateOrdersDiagnostics.getAppServiceCertificateOrderDetectorResponse,
  "Microsoft.CertificateRegistration call to get a detector response from App Lens."
);
