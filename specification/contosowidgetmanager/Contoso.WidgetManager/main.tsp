import "@typespec/http";
import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "../Contoso.WidgetManager.Shared";
import "./client.tsp";

using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.Core;

@useAuth(AadOauth2Auth<["https://contoso.azure.com/.default"]>)
@service(#{ title: "Contoso Widget Manager" })
@versioned(Contoso.WidgetManager.Versions)
namespace Azure.Contoso.WidgetManager;

@doc("Versions info.")
enum Versions {
  @doc("The 2022-11-01-preview version.")
  v2022_11_01_Preview: "2022-11-01-preview",

  @doc("The 2022-12-01 version.")
  v2022_12_01: "2022-12-01",

  @doc("The 2027-03-01-preview version.")
  @previewVersion
  v2027_03_01_Preview: "2027-03-01-preview",
}

@doc("A recurring maintenance window for a widget.")
@added(Versions.v2027_03_01_Preview)
model MaintenanceWindow {
  @doc("Day of the week the window starts.")
  dayOfWeek: string;

  @doc("Start time of the window in UTC, formatted as HH:mm.")
  startTime: string;

  @doc("Length of the window in minutes.")
  durationInMinutes: int32;
}

@doc("A maintenance event that ran on a widget.")
@added(Versions.v2027_03_01_Preview)
@resource("maintenanceEvents")
@parentResource(WidgetSuite)
model MaintenanceEvent {
  @key("eventId")
  @doc("The event ID.")
  @visibility(Lifecycle.Read)
  eventId: string;

  @doc("When the event started.")
  startedAt: utcDateTime;

  @doc("When the event ended, if it has ended.")
  endedAt?: utcDateTime;

  @doc("Outcome of the event.")
  status: string;
}

@doc("A widget.")
@resource("widgets")
model WidgetSuite {
  @key("widgetName")
  @doc("The widget name.")
  @visibility(Lifecycle.Read)
  name: string;

  @doc("The ID of the widget's manufacturer.")
  manufacturerId: string;

  @doc("The faked shared model.")
  sharedModel?: FakedSharedModel;

  @doc("The maintenance window for the widget.")
  @added(Versions.v2027_03_01_Preview)
  maintenanceWindow?: MaintenanceWindow;
}

interface Widgets {
  @doc("Fetch a Widget by name.")
  getWidget is ResourceRead<WidgetSuite>;

  @doc("Gets status of a Widget operation.")
  getWidgetOperationStatus is GetResourceOperationStatus<WidgetSuite>;

  @doc("Creates or updates a Widget asynchronously.")
  @pollingOperation(Widgets.getWidgetOperationStatus)
  createOrUpdateWidget is StandardResourceOperations.LongRunningResourceCreateOrUpdate<WidgetSuite>;

  @doc("Delete a Widget asynchronously.")
  @pollingOperation(Widgets.getWidgetOperationStatus)
  deleteWidget is LongRunningResourceDelete<WidgetSuite>;

  @doc("List Widget resources")
  listWidgets is ResourceList<
    WidgetSuite,
    {
      parameters: StandardListQueryParameters;
    }
  >;

  @doc("Get a maintenance event for a widget.")
  @added(Versions.v2027_03_01_Preview)
  getMaintenanceEvent is ResourceRead<MaintenanceEvent>;

  @doc("List maintenance events for a widget.")
  @added(Versions.v2027_03_01_Preview)
  listMaintenanceEvents is ResourceList<MaintenanceEvent>;
}
