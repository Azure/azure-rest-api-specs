import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./Pool.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.DevCenter;

@doc("Represents a Schedule to execute a task.")
@parentResource(Pool)
model Schedule is Azure.ResourceManager.ProxyResource<ScheduleProperties> {
  ...ResourceNameParameter<
    Resource = Schedule,
    KeyName = "scheduleName",
    SegmentName = "schedules",
    NamePattern = "^[-\\w]+$"
  >;
}

@armResourceOperations
interface Schedules {
  @doc("Gets a schedule resource.")
  get is ArmResourceRead<
    Schedule,
    Parameters = {
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing Schedules.get.$top retains the $top query parameter for GET operations; preserve wire compatibility."
      @doc("The maximum number of resources to return from the operation. Example: '$top=10'.")
      @query("$top")
      $top?: int32;
    }
  >;

  @doc("Creates or updates a Schedule.")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    Schedule,
    Parameters = {
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing Schedules.createOrUpdate.$top retains the $top query parameter for PUT operations; preserve wire compatibility."
      @doc("The maximum number of resources to return from the operation. Example: '$top=10'.")
      @query("$top")
      $top?: int32;
    }
  >;

  @doc("Partially updates a Schedule.")
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchAsync<
    Schedule,
    PatchModel = ScheduleUpdate,
    Parameters = {
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing Schedules.update.$top retains the $top query parameter for PATCH operations; preserve wire compatibility."
      @doc("The maximum number of resources to return from the operation. Example: '$top=10'.")
      @query("$top")
      $top?: int32;
    },
    LroHeaders = ArmLroLocationHeader,
    Response =
      | Schedule
      | ArmAcceptedLroResponse<
          "Resource update request accepted.",
          ArmLroLocationHeader<FinalResult = Schedule>
        >
  >;

  @doc("Deletes a Schedule.")
  delete is ArmResourceDeleteWithoutOkAsync<
    Schedule,
    Parameters = {
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing Schedules.delete.$top retains the $top query parameter for DELETE operations; preserve wire compatibility."
      @doc("The maximum number of resources to return from the operation. Example: '$top=10'.")
      @query("$top")
      $top?: int32;
    },
    LroHeaders = ArmLroLocationHeader
  >;

  @doc("Lists schedules for a pool.")
  listByPool is ArmResourceListByParent<
    Schedule,
    Parameters = {
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @doc("The maximum number of resources to return from the operation. Example: '$top=10'.")
      @query("$top")
      $top?: int32;
    },
    Response = ScheduleListResult
  >;
}

@@maxLength(Schedule.name, 100);
@@minLength(Schedule.name, 1);
@@doc(Schedule.name, "The name of the schedule that uniquely identifies it.");
@@doc(Schedule.properties, "Properties of a Schedule resource");
@@doc(
  Schedules.createOrUpdate::parameters.resource,
  "Represents a scheduled task"
);
@@doc(Schedules.update::parameters.properties, "Represents a scheduled task.");
