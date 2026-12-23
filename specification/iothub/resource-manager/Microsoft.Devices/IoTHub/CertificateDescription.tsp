import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./IotHubDescription.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Devices;
/**
 * The X509 Certificate.
 */
@parentResource(IotHubDescription)
model CertificateDescription
  is Azure.ResourceManager.ProxyResource<CertificateProperties> {
  ...ResourceNameParameter<
    Resource = CertificateDescription,
    KeyName = "certificateName",
    SegmentName = "certificates",
    NamePattern = "^[A-Za-z0-9-._]{1,64}$"
  >;

  /**
   * The entity tag.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "etag is exposed at the resource envelope root in the published API; retained at this position to preserve backward compatibility."
  @visibility(Lifecycle.Read)
  etag?: string;
}

@armResourceOperations(#{ omitTags: true })
interface CertificateDescriptions {
  /**
   * Returns the certificate.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorDetails for its error response."
  @summary("Get the certificate.")
  @tag("Certificates")
  get is ArmResourceRead<CertificateDescription, Error = ErrorDetails>;

  /**
   * Adds new or replaces existing certificate.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorDetails for its error response."
  @summary("Upload the certificate to the IoT hub.")
  @tag("Certificates")
  createOrUpdate is ArmResourceCreateOrReplaceSync<
    CertificateDescription,
    Parameters = {
      /**
       * ETag of the Certificate. Do not specify for creating a brand new certificate. Required to update an existing certificate.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "'If-Match' is a standard HTTP header name (RFC 9110) and must retain its canonical casing."
      @header("If-Match")
      `If-Match`?: string;
    },
    Error = ErrorDetails
  >;

  /**
   * Deletes an existing X509 certificate or does nothing if it does not exist.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorDetails for its error response."
  @summary("Delete an X509 certificate.")
  @tag("Certificates")
  delete is ArmResourceDeleteSync<
    CertificateDescription,
    Parameters = {
      /**
       * ETag of the Certificate.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "'If-Match' is a standard HTTP header name (RFC 9110) and must retain its canonical casing."
      @header("If-Match")
      `If-Match`: string;
    },
    Error = ErrorDetails
  >;

  /**
   * Returns the list of certificates.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorDetails for its error response."
  @summary("Get the certificate list.")
  @tag("Certificates")
  listByIotHub is Azure.ResourceManager.Legacy.ArmListSinglePageByParent<
    CertificateDescription,
    Response = ArmResponse<CertificateListDescription>,
    Error = ErrorDetails
  >;

  /**
   * Generates verification code for proof of possession flow. The verification code will be used to generate a leaf certificate.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorDetails for its error response."
  @summary("Generate verification code for proof of possession flow.")
  @tag("Certificates")
  generateVerificationCode is ArmResourceActionSync<
    CertificateDescription,
    void,
    ArmResponse<CertificateWithNonceDescription>,
    Parameters = {
      /**
       * ETag of the Certificate.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "'If-Match' is a standard HTTP header name (RFC 9110) and must retain its canonical casing."
      @header("If-Match")
      `If-Match`: string;
    },
    Error = ErrorDetails
  >;

  /**
   * Verifies the certificate's private key possession by providing the leaf cert issued by the verifying pre uploaded certificate.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorDetails for its error response."
  @summary("Verify certificate's private key possession.")
  @tag("Certificates")
  verify is ArmResourceActionSync<
    CertificateDescription,
    CertificateVerificationDescription,
    ArmResponse<CertificateDescription>,
    Parameters = {
      /**
       * ETag of the Certificate.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "'If-Match' is a standard HTTP header name (RFC 9110) and must retain its canonical casing."
      @header("If-Match")
      `If-Match`: string;
    },
    Error = ErrorDetails
  >;
}

@@doc(CertificateDescription.name, "The name of the certificate");
@@doc(
  CertificateDescription.properties,
  "The description of an X509 CA Certificate."
);
@@doc(
  CertificateDescriptions.createOrUpdate::parameters.resource,
  "The certificate body."
);
@@doc(
  CertificateDescriptions.verify::parameters.body,
  "The name of the certificate"
);
