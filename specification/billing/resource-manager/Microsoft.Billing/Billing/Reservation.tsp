import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./ReservationOrder.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Billing;
/**
 * The definition of the reservation.
 */
@tenantResource
@parentResource(ReservationOrder)
model Reservation is Azure.ResourceManager.ProxyResource<ReservationProperty> {
  ...ResourceNameParameter<
    Resource = Reservation,
    KeyName = "reservationId",
    SegmentName = "reservations",
    NamePattern = ""
  >;

  /** The location of the reservation. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read, Lifecycle.Create)
  location?: string;

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  etag?: int32;

  /** Tags for this reservation */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  tags?: Record<string>;

  /**
   * The sku information associated to this reservation
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  sku?: ReservationSkuProperty;
}

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published Reservation tracked resource does not expose a PUT operation."
@armResourceOperations(#{ omitTags: true })
interface Reservations {
  /**
   * Get specific Reservation details in the billing account.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Reservations.getByReservationOrder; renaming it would change the client API."
  @summary("Get Reservation details in the billing account.")
  @tag("Reservation")
  getByReservationOrder is ArmResourceRead<
    Reservation,
    BaseParameters = Azure.ResourceManager.Foundations.TenantBaseParameters,
    Parameters = {
      /**
       * May be used to expand the detail information of some properties.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing Reservations.getByReservationOrder.expand retains the expand query parameter for GET operations; preserve wire compatibility."
      @query("expand")
      expand?: string;
    }
  >;

  /**
   * Update reservation by billing account.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  @tag("Reservation")
  @patch(#{ implicitOptionality: false })
  updateByBillingAccount is ArmCustomPatchAsync<
    Reservation,
    PatchModel = Patch,
    BaseParameters = Azure.ResourceManager.Foundations.TenantBaseParameters,
    LroHeaders = ArmAsyncOperationHeader<FinalResult = Reservation> &
      ArmLroLocationHeader<FinalResult = Reservation> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * List Reservations within a single ReservationOrder in the billing account.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Reservations.listByReservationOrder; renaming it would change the client API."
  @summary("Get Reservations in a given reservation Order in the billing account")
  @tag("Reservations")
  listByReservationOrder is ArmResourceListByParent<
    Reservation,
    BaseParameters = Azure.ResourceManager.Foundations.TenantBaseParameters,
    Response = ArmResponse<ReservationList>
  >;
}

@@doc(Reservation.name, "Id of the reservation item");
@@doc(Reservation.properties, "The properties associated to this reservation");
@@doc(
  Reservations.updateByBillingAccount::parameters.properties,
  "Request body for patching a reservation"
);
