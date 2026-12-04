import "../common/models.tsp";
import "../insights/models.tsp";

using TypeSpec.Rest;
using TypeSpec.OpenAPI;

namespace Azure.AI.Projects;

const SchedulesRequiredPreviews = #{
  required_previews: #[FoundryFeaturesOptInKeys.schedules_v1_preview],
};

@doc("Schedule provisioning status.")
union ScheduleProvisioningStatus {
  string,

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Represents the creation status of the schedule.")
  Creating: "Creating",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Represents the updating status of the schedule.")
  Updating: "Updating",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Represents the deleting status of the schedule.")
  Deleting: "Deleting",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Represents the succeeded status of the schedule.")
  Succeeded: "Succeeded",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Represents the failed status of the schedule.")
  Failed: "Failed",
}

@doc("Type of the trigger.")
union TriggerType {
  string,

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Cron based trigger.")
  Cron: "Cron",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Recurrence based trigger.")
  Recurrence: "Recurrence",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("One-time trigger.")
  OneTime: "OneTime",
}

@doc("Base model for Trigger of the schedule.")
@discriminator("type")
model Trigger {
  @doc("Type of the trigger.")
  type: TriggerType;
}

@doc("Cron based trigger.")
model CronTrigger extends Trigger {
  type: TriggerType.Cron;

  @doc("Five-field cron expression that defines the schedule frequency: minute hour day-of-month month day-of-week.")
  expression: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
  @doc("Time zone for the cron schedule. Defaults to `UTC`.")
  timeZone?: string = "UTC";

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Start time for the cron schedule in ISO 8601 format.")
  startTime?: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("End time for the cron schedule in ISO 8601 format.")
  endTime?: string;
}

@doc("Recurrence type.")
union RecurrenceType {
  string,

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Hourly recurrence pattern.")
  Hourly: "Hourly",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Daily recurrence pattern.")
  Daily: "Daily",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Weekly recurrence pattern.")
  Weekly: "Weekly",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Monthly recurrence pattern.")
  Monthly: "Monthly",
}

@doc("Days of the week for recurrence schedule.")
union DayOfWeek {
  string,

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Sunday.")
  Sunday: "Sunday",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Monday.")
  Monday: "Monday",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Tuesday.")
  Tuesday: "Tuesday",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Wednesday.")
  Wednesday: "Wednesday",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Thursday.")
  Thursday: "Thursday",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Friday.")
  Friday: "Friday",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Saturday.")
  Saturday: "Saturday",
}

@doc("Recurrence schedule model.")
@discriminator("type")
model RecurrenceSchedule {
  @doc("Recurrence type for the recurrence schedule.")
  type: RecurrenceType;
}

@doc("Hourly recurrence schedule.")
model HourlyRecurrenceSchedule extends RecurrenceSchedule {
  type: RecurrenceType.Hourly;
}

@doc("Daily recurrence schedule.")
model DailyRecurrenceSchedule extends RecurrenceSchedule {
  @doc("Daily recurrence type.")
  type: RecurrenceType.Daily;

  @doc("Hours for the recurrence schedule. If omitted, the service uses the current UTC hour when the schedule is created.")
  hours?: int32[];
}

@doc("Weekly recurrence schedule.")
model WeeklyRecurrenceSchedule extends RecurrenceSchedule {
  @doc("Weekly recurrence type.")
  type: RecurrenceType.Weekly;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Days of the week for the recurrence schedule.")
  daysOfWeek: DayOfWeek[];
}

@doc("Monthly recurrence schedule.")
model MonthlyRecurrenceSchedule extends RecurrenceSchedule {
  @doc("Monthly recurrence type.")
  type: RecurrenceType.Monthly;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Days of the month for the recurrence schedule.")
  daysOfMonth: int32[];
}

@doc("Recurrence based trigger.")
model RecurrenceTrigger extends Trigger {
  @doc("Type of the trigger.")
  type: TriggerType.Recurrence;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Start time for the recurrence schedule in ISO 8601 format.")
  startTime?: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("End time for the recurrence schedule in ISO 8601 format.")
  endTime?: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
  @doc("Time zone for the recurrence schedule. Defaults to `UTC`.")
  timeZone?: string = "UTC";

  @doc("Interval for the recurrence schedule.")
  interval: int32;

  @doc("Recurrence schedule for the recurrence trigger.")
  schedule: RecurrenceSchedule;
}

@doc("One-time trigger.")
model OneTimeTrigger extends Trigger {
  type: TriggerType.OneTime;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Date and time for the one-time trigger in ISO 8601 format.")
  triggerAt: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
  @doc("Time zone for the one-time trigger. Defaults to `UTC`.")
  timeZone?: string = "UTC";
}

@doc("Type of the task.")
@extension("x-ms-foundry-meta", SchedulesRequiredPreviews)
union ScheduleTaskType {
  string,

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Evaluation task.")
  Evaluation: "Evaluation",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Insight task.")
  Insight: "Insight",
}

@doc("Schedule task model.")
@discriminator("type")
@extension("x-ms-foundry-meta", SchedulesRequiredPreviews)
model ScheduleTask {
  @doc("Type of the task.")
  type: ScheduleTaskType;

  @doc("Configuration for the task.")
  configuration?: Record<string>;
}

@doc("Evaluation task for the schedule.")
@extension("x-ms-foundry-meta", SchedulesRequiredPreviews)
model EvaluationScheduleTask extends ScheduleTask {
  type: ScheduleTaskType.Evaluation;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Identifier of the evaluation group.")
  evalId: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("The evaluation run payload.")
  evalRun: Record<unknown>;
}

@doc("Insight task for the schedule.")
@extension("x-ms-foundry-meta", SchedulesRequiredPreviews)
model InsightScheduleTask extends ScheduleTask {
  type: ScheduleTaskType.Insight;

  @doc("The insight payload.")
  insight: Insight;
}

@resource("schedules")
@doc("Schedule model.")
@extension("x-ms-foundry-meta", SchedulesRequiredPreviews)
model Schedule {
  @doc("Identifier of the schedule.")
  @key("id")
  @visibility(Lifecycle.Read)
  id: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Name of the schedule.")
  displayName?: string;

  @doc("Description of the schedule.")
  description?: string;

  #suppress "@azure-tools/typespec-autorest/union-unsupported"
  @doc("Enabled status of the schedule.")
  enabled: boolean;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Provisioning status of the schedule.")
  @visibility(Lifecycle.Read)
  provisioningStatus?: ScheduleProvisioningStatus;

  @doc("Trigger for the schedule.")
  trigger: Trigger;

  @doc("Task for the schedule.")
  task: ScheduleTask;

  @doc("Schedule's tags. Unlike properties, tags are fully mutable.")
  tags?: Record<string>;

  @doc("Schedule's properties. Unlike tags, properties are add-only. Once added, a property cannot be removed.")
  properties?: Record<string>;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @visibility(Lifecycle.Read)
  @doc("System metadata for the resource.")
  systemData: Record<string>;
}

@doc("Schedule run model.")
@parentResource(Schedule)
@resource("runs")
@extension("x-ms-foundry-meta", SchedulesRequiredPreviews)
model ScheduleRun {
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Identifier of the schedule run.")
  @key("runId")
  @visibility(Lifecycle.Read)
  @encodedName("application/json", "id")
  runId: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Identifier of the schedule.")
  scheduleId: string;

  #suppress "@azure-tools/typespec-autorest/union-unsupported"
  @doc("Trigger success status of the schedule run.")
  @visibility(Lifecycle.Read)
  success: boolean;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Trigger time of the schedule run.")
  triggerTime?: string;

  @doc("Error information for the schedule run.")
  @visibility(Lifecycle.Read)
  error?: string;

  @doc("Properties of the schedule run.")
  @visibility(Lifecycle.Read)
  properties: Record<string>;
}
