import "./models.tsp";

using TypeSpec.Http;

namespace Azure.AI.Projects;

alias SchedulesPreviewHeader = WithRequiredFoundryPreviewHeader<FoundryFeaturesOptInKeys.schedules_v1_preview>;

alias SchedulesFilterQueryParams = {
  /** The type query parameter. */
  @query("type")
  @doc("Filter by the type of schedule.")
  type?: ScheduleTaskType;

  /** The enabled query parameter. */
  @query("enabled")
  @doc("Filter by the enabled status.")
  enabled?: boolean;
};

alias SchedulesCreateOrUpdateParams = {
  ...SchedulesPreviewHeader;

  #suppress "@azure-tools/typespec-azure-core/no-openapi-client-extensions" "Existing API contract: retain this x-ms-* OpenAPI extension for compatibility."
  @doc("The resource instance.")
  @Http.bodyRoot
  @TypeSpec.OpenAPI.extension("x-ms-client-name", "resource")
  resource: Schedule;
};

@tag("Schedules")
interface Schedules {
  /** Deletes the specified schedule resource. */
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Schedules.deleteSchedule; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "We need explicit definition for header support"
  @summary("Delete a schedule")
  @Http.delete
  delete is FoundryResourceOperation<
    Schedule,
    {
      ...SchedulesPreviewHeader;
    },
    Http.NoContentResponse
  >;

  /** Retrieves the specified schedule resource. */
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Schedules.getSchedule; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "We need explicit definition for header support"
  @summary("Get a schedule")
  get is FoundryResourceOperation<
    Schedule,
    {
      ...SchedulesPreviewHeader;
    },
    Azure.Core.Foundations.ResourceOkResponse<Schedule>
  >;

  /** Returns schedules that match the supplied type and enabled filters. */
  #suppress "@azure-tools/typespec-foundry-core/standard-pagination" "Back compat: Existing list operation; changing its paging parameters or response would break clients."
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Schedules.listSchedules; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "We need explicit definition for header support"
  @summary("List schedules")
  @Rest.listsResource(Schedule)
  list is FoundryResourceList<
    Schedule,
    SchedulesFilterQueryParams & SchedulesPreviewHeader,
    Azure.Core.Page<Schedule>
  >;

  /** Creates a new schedule or updates an existing schedule with the supplied definition. */
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Schedules.createOrUpdateSchedule; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "We need explicit definition for header support"
  @summary("Create or update a schedule")
  @Http.put
  createOrUpdate is FoundryResourceOperation<
    Schedule,
    SchedulesCreateOrUpdateParams,
    Azure.Core.Foundations.ResourceCreatedOrOkResponse<Schedule>
  >;

  /** Retrieves the specified run for a schedule. */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Schedules.getScheduleRun; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations"
  @summary("Get a schedule run")
  @route("schedules/{schedule_id}/runs/{run_id}")
  @get
  getRun is FoundryDataPlaneOperation<
    {
      /** The schedule id path parameter. */
      @path
      @doc("The unique identifier of the schedule.")
      schedule_id: string;

      /** The run id path parameter. */
      @path
      @doc("The unique identifier of the schedule run.")
      run_id: string;

      ...SchedulesPreviewHeader;
    },
    OkResponse & ScheduleRun
  >;

  /** Returns schedule runs that match the supplied filters. */
  #suppress "@azure-tools/typespec-foundry-core/standard-pagination" "Back compat: Existing list operation; changing its paging parameters or response would break clients."
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Schedules.listScheduleRuns; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "We need explicit definition for header support"
  @summary("List schedule runs")
  @Rest.listsResource(ScheduleRun)
  listRuns is FoundryResourceList<
    ScheduleRun,
    SchedulesFilterQueryParams & SchedulesPreviewHeader,
    Azure.Core.Page<ScheduleRun>
  >;
}
