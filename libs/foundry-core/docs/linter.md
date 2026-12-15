# Foundry Core lint rules

`@azure-tools/typespec-foundry-core` provides lint rules for the Foundry data-plane API
patterns: naming, operation templates, preview opt-in keys, pagination, jobs, shared types,
extensible values and the documentation that SDK users depend on. They automate the mechanical
checks that Foundry's TypeSpec review applies to pull requests, so authors get this feedback when
they compile instead of in review comments.

The rules run only in TypeSpec projects that enable them. The Foundry data-plane project at
[`specification/ai-foundry/data-plane/Foundry`](../../../specification/ai-foundry/data-plane/Foundry/tspconfig.yaml)
is currently the only one, so other specifications are not affected.

## Enable the rules

Extend the `data-plane` ruleset in the project's `tspconfig.yaml`, after the required Azure
rulesets:

```yaml
linter:
  extends:
    - "@azure-tools/typespec-azure-rulesets/data-plane"
    - "@azure-tools/typespec-foundry-core/data-plane"
```

The order matters, because the ruleset applies Foundry-specific casing and replaces selected
upstream rules with OpenAI-aware wrappers. See [upstream rule settings](#upstream-rule-settings).

TypeSpec Validation compiles with warnings treated as errors, so every finding must be fixed or
explicitly excepted before a pull request can merge.

## Scope

Foundry serves OpenAI-compatible APIs under `/openai/`. Those routes, and the models used only by
them, follow the external OpenAI wire contract, which takes precedence over Foundry patterns.
Foundry route and model rules, as well as the upstream wrappers described in
[upstream rule settings](#upstream-rule-settings), skip targets used only by `/openai/` routes.
Declarations shared with Foundry operations remain checked. The Azure Core casing check does not
make this distinction.

Some rules depend on the direction in which data travels. The value-casing rule checks values
that appear in requests or responses. The documentation rules check properties that callers can
send in a request, and `extensible-output-union` checks unions and enums that can appear in a
response. Direction follows the operations' parameters and return types, including base models,
the derived models of a model that is referenced directly, array elements, union variants and
property visibility. A base model reached only from one of its derived models does not make the
other derived models reachable.

Findings are reported only for declarations in the project, never for library types such as the
OpenAI models imported from `@azure-tools/openai-typespec`.

## Exceptions

When a reviewed design intentionally departs from a pattern, suppress the finding on the
declaration and explain why. External identifiers, such as published model names in a union of
known values, are a typical example:

```tsp
#suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Known values are published model names."
union TranscriptionModel {
  string,
  whisper_1: "whisper-1",
}
```

Declarations that predate the rules are suppressed the same way. Most suppressions give a reason
that starts with `Back compat:`, because a fix would change the released wire or SDK contract.
Suppressions of the documentation and modeling rules instead say that the declaration predates
the rule, because those fixes do not break clients. Remove a suppression when you fix its
declaration, and do not copy suppressions to new code.

## Upstream rule settings

The `data-plane` ruleset changes one Azure Core rule and disables another because their defaults
conflict with Foundry patterns:

- [`@azure-tools/typespec-azure-core/casing-style`](https://azure.github.io/typespec-azure/docs/libraries/azure-core/rules/casing-style)
  requires `snake_case` property names instead of `camelCase`. It checks the TypeSpec name of
  every property in the project, including headers, query and path parameters, so give a
  parameter a `snake_case` name and its wire name in the decorator, such as
  `@header("Content-Type") content_type`. Model and operation template names are not checked,
  because Foundry model names keep acronyms such as `AI` and `MCP`, and the job operation
  templates are `camelCase`. Operation, interface and namespace names keep the Azure casing.
- [`@azure-tools/typespec-azure-core/use-standard-operations`](https://azure.github.io/typespec-azure/docs/libraries/azure-core/rules/use-standard-operations)
  is disabled, because Foundry operations use `FoundryDataPlaneOperation` rather than the
  `Azure.Core` operation signatures. [`use-data-plane-operation`](#use-data-plane-operation)
  checks them instead.

The ruleset also replaces these upstream rules with Foundry Core wrappers. Each wrapper retains the
upstream check for Foundry declarations and skips diagnostics exclusive to OpenAI-compatible
operations. A declaration used by both APIs is still checked. Usage follows the operations' types
in every direction, including the types of earlier API versions, models copied or spread into
used models, and the enums and unions of referenced members.

Azure Core:

- [`bad-record-type`](https://azure.github.io/typespec-azure/docs/libraries/azure-core/rules/bad-record-type)
- [`documentation-required`](https://azure.github.io/typespec-azure/docs/libraries/azure-core/rules/documentation-required)
- [`no-closed-literal-union`](https://azure.github.io/typespec-azure/docs/libraries/azure-core/rules/no-closed-literal-union)
- [`no-enum`](https://azure.github.io/typespec-azure/docs/libraries/azure-core/rules/no-enum)
- [`no-multiple-discriminator`](https://azure.github.io/typespec-azure/docs/libraries/azure-core/rules/no-multiple-discriminator)
- [`no-nullable`](https://azure.github.io/typespec-azure/docs/libraries/azure-core/rules/no-nullable)
- [`no-openapi`](https://azure.github.io/typespec-azure/docs/libraries/azure-core/rules/no-openapi)
- [`no-query-explode`](https://azure.github.io/typespec-azure/docs/libraries/azure-core/rules/no-query-explode)
- [`no-response-body`](https://azure.github.io/typespec-azure/docs/libraries/azure-core/rules/no-response-body)
- [`no-string-discriminator`](https://azure.github.io/typespec-azure/docs/libraries/azure-core/rules/no-string-discriminator)
- [`no-unknown`](https://azure.github.io/typespec-azure/docs/libraries/azure-core/rules/no-unknown)
- [`operation-missing-api-version`](https://azure.github.io/typespec-azure/docs/libraries/azure-core/rules/operation-missing-api-version)
- [`use-standard-names`](https://azure.github.io/typespec-azure/docs/libraries/azure-core/rules/use-standard-names)

Client Generator Core:

- [`property-name-conflict`](https://azure.github.io/typespec-azure/docs/libraries/typespec-client-generator-core/rules/property-name-conflict)

A wrapper reports under the Foundry Core rule ID, so suppress its findings with that ID, such as
`#suppress "@azure-tools/typespec-foundry-core/no-enum"`. Suppressions with the upstream ID, such as
`@azure-tools/typespec-azure-core/no-enum`, no longer apply in projects that extend this ruleset.
Declarations used only by OpenAI-compatible operations need no suppression.

```tsp
model Widget {
  widgetId: string; // ❌ casing-style
  created_at: FoundryTimestamp; // ✅
}
```

## What the rules do not check

Several review checks need a released baseline, the pull request diff or human judgment, so they
remain part of the TypeSpec review rather than lint rules:

- GA compatibility, such as preview gating applied to a released operation or a shared model
  change that breaks an unchanged GA operation.
- The order of union members. New members must be appended, which requires the previous version
  of the union.
- Alignment with the feature's experience specification, and coverage of custom SDK or service
  work that TypeSpec does not generate.
- Changes to emitters, build configuration and other infrastructure.
- Design decisions such as whether a resource is contained by its parent, whether an operation
  should be a job, whether a preview header should be required or conditional, and which bounds
  are the narrowest valid ones.

## Rules

| Rule                                                          | Checks                                                                |
| ------------------------------------------------------------- | --------------------------------------------------------------------- |
| [`route-casing`](#route-casing)                               | Route segments and actions are lowercase `snake_case`.                |
| [`flat-routes`](#flat-routes)                                 | Routes start with a top-level collection.                             |
| [`action-separator`](#action-separator)                       | Actions use the `:` separator.                                        |
| [`job-route-naming`](#job-route-naming)                       | Job collections are named `<attributive_noun>_jobs`.                  |
| [`use-data-plane-operation`](#use-data-plane-operation)       | Operations use `FoundryDataPlaneOperation` or a template built on it. |
| [`preview-feature-key`](#preview-feature-key)                 | `Foundry-Features` keys use the standard values and member names.     |
| [`standard-pagination`](#standard-pagination)                 | List operations use `AgentsPagedResult<T>` and the common page query. |
| [`use-job-templates`](#use-job-templates)                     | Job operations use the job templates and `JobLike` models.            |
| [`complete-job-operations`](#complete-job-operations)         | Job collections expose all five standard operations.                  |
| [`enum-value-casing`](#enum-value-casing)                     | String values on the wire are `snake_case`.                           |
| [`extensible-output-union`](#extensible-output-union)         | Response values use extensible unions with a `string` variant.        |
| [`use-union-variant-reference`](#use-union-variant-reference) | Literals reference the named union member that they repeat.           |
| [`no-object-marker`](#no-object-marker)                       | Models do not add `object` marker properties.                         |
| [`use-foundry-timestamp`](#use-foundry-timestamp)             | Date-time properties use `FoundryTimestamp`.                          |
| [`document-service-default`](#document-service-default)       | Request defaults are documented in the standard form.                 |
| [`document-numeric-range`](#document-numeric-range)           | Request numeric bounds are stated in the documentation.               |
| [`document-string-length`](#document-string-length)           | Request string length limits are stated in the documentation.         |

### route-casing

Static route segments and `:action` names must be lowercase, with `_` as the word delimiter. The
rule reports segments that contain uppercase letters or hyphens. Path parameter names are not
checked.

```tsp
// ❌
@route("/dataGenerationJobs")
@route("/widgets/{widget_id}:runAgent")

// ✅
@route("/data_generation_jobs")
@route("/widgets/{widget_id}:run_agent")
```

### flat-routes

Independent resources get their own top-level collection; Foundry routes do not nest unrelated
resources or start with a namespace prefix. The rule reports routes whose first two segments are
both static.

```tsp
// ❌ A namespace prefix, and a collection nested in a collection.
@route("/inventory/widgets")
@route("/widgets/components")

// ✅
@route("/widget_components")
@route("/widgets/{widget_id}/versions/{version}")
@route("/agents/{agent_name}/endpoint")
```

Below an identifier, nesting is valid only when the inner resource is contained by its parent,
and a singleton sub-resource such as `endpoint` can contain further segments. The rule cannot
decide containment, so reviewers still check deeper nesting.

### action-separator

Actions are appended to the resource path with `:`. The rule reports a final route segment that
starts with a common action verb, such as `cancel`, `start`, `import` or `publish`. A compound
noun that ends in a plural noun, such as `transfer_targets`, names a collection and is not
reported.

```tsp
// ❌
@route("/widgets/{widget_id}/cancel")

// ✅
@route("/widgets/{widget_id}:cancel")
```

### job-route-naming

Job collections use the `<attributive_noun>_jobs` pattern, with only the head noun pluralized.
The rule reports a bare `jobs` segment, including `jobs` nested under another collection, and a
singular `_job` collection.

```tsp
// ❌
@route("/jobs")
@route("/widget_exports/jobs")
@route("/widget_export_job/{job_id}")

// ✅
@route("/widget_export_jobs")
```

### use-data-plane-operation

Foundry operations are built on `FoundryDataPlaneOperation`, which supplies the `api-version`
query parameter, client request ID support and the standard error response. The rule reports
operations that do not derive, through `is`, from `FoundryDataPlaneOperation`, which the preview
and job templates also use, or from Foundry Core's `Foundations.Operation`.

```tsp
// ❌
@get op getWidget(@path widget_id: string): Widget;

// ✅
@get op getWidget is FoundryDataPlaneOperation<{ @path widget_id: string }, Widget>;
```

### preview-feature-key

Preview opt-in keys sent in the `Foundry-Features` header use `FeatureName=V<n>Preview` wire
values, and their union members use the matching `feature_name_v<n>_preview` identifiers. A
breaking change during preview increments both. The rule checks every union, union variant and
literal used as a `Foundry-Features` header value. Member names are compared with the feature
name without regard to case or underscores, so `github_copilot_v1_preview` matches
`GitHubCopilot=V1Preview`.

```tsp
union FoundryFeaturesOptInKeys {
  widgets_v1_preview: "Widgets=V1Preview", // ✅
  gadgets_v1_preview: "Gadgets=V2Preview", // ❌ The member must be gadgets_v2_preview.
  sprockets_preview: "sprockets-preview", // ❌ The value must use Sprockets=V1Preview.
}
```

### standard-pagination

List endpoints use cursor-based pagination. The rule reports `@list` operations that do not
return the `AgentsPagedResult<T>` shape (`data`, `first_id`, `last_id` and `has_more`), or that
do not accept the `limit`, `order`, `after` and `before` query parameters of
`CommonPageQueryParameters`.

```tsp
@get
@list
op listWidgets is FoundryDataPlaneOperation<
  { ...CommonPageQueryParameters },
  AgentsPagedResult<Widget>
>;
```

### use-job-templates

Long-running jobs use the shared job templates and lifecycle. On a `*_jobs` collection, the rule
identifies the five lifecycle operations by verb and route shape: create (`POST` on the
collection, or `PUT` on a job), get, list, cancel (`POST` on `{job_id}:cancel`) and delete. It
reports lifecycle operations that do not use `postJob`, `putJob`, `queryJobStatus`, `listJobs`,
`cancelJob`, `deleteJob`, their `*Preview` variants or Foundry Core's `StandardOperations`. It
also reports a job model passed to those templates that is not defined with `JobLike`. Other job
sub-resources and actions are not checked.

```tsp
model WidgetExportJob is JobLike<WidgetExportResult, WidgetExportInputs>;

@route("/widget_export_jobs")
interface WidgetExportJobs {
  create is postJob<WidgetExportJob>;
  getStatus is queryJobStatus<WidgetExportJob>;
  list is listJobs<WidgetExportJob>;
  cancel is cancelJob<WidgetExportJob>;
  delete is deleteJob;
}
```

### complete-job-operations

A job collection exposes all five standard operations: create, get, list, cancel and delete. The
rule reports the create operation of a collection that is missing any of the others. If the
reviewed design deliberately omits one, suppress the finding on the create operation and give
the reason.

### enum-value-casing

String values of unions, enums and literal-typed properties that appear in requests or responses
are `snake_case`. Dot-separated `snake_case` names, such as the event type
`response.output_text.delta`, are accepted. `Foundry-Features` keys are checked by
`preview-feature-key` instead.

```tsp
union WidgetState {
  string,
  in_progress: "in_progress", // ✅
  notStarted: "NotStarted", // ❌
}
```

### extensible-output-union

Output models and shared input and output models use extensible string unions, so that existing
clients can handle values that are added later. The rule reports closed string unions, enums and
inline unions of two or more string literals that can appear in a response. Types used only in
requests are not checked, because a reviewed input-only contract may deliberately reject unknown
values.

```tsp
// ✅
union WidgetState {
  string,
  active: "active",
  deleted: "deleted",
}

// ❌ When used in a response.
union WidgetColor {
  red: "red",
  blue: "blue",
}
```

The fix is to add the `string` variant. Do not remove an existing `string` variant, or replace
string values with object variants, to make a union closed.

### use-union-variant-reference

When a literal identifies a variant of a named union, reference the named member instead of
repeating its value. The rule reports a string literal property declared in a derived model when
the base model types the same property with a union or enum that has a member with that value.
Literals in shared shapes that are spread into several models are not reported.

```tsp
union RoutineTriggerType {
  string,
  timer: "timer",
}

@discriminator("type")
model RoutineTrigger {
  type: RoutineTriggerType;
}

model TimerTrigger extends RoutineTrigger {
  type: RoutineTriggerType.timer; // ✅ Instead of type: "timer".
}
```

### no-object-marker

Models do not add an `object` property that only repeats the model type as a string value, since
SDK emitters already know the model type. The rule reports an `object` property typed with a
single string value unless it is the model's discriminator.

```tsp
model Widget {
  object: "widget"; // ❌
  id: string;
}
```

### use-foundry-timestamp

Foundry timestamps are Unix epoch seconds. The rule reports properties typed with `utcDateTime`,
`offsetDateTime` or a scalar derived from them other than `FoundryTimestamp`, including nullable
and array types, even when the property has its own `@encode` decorator. HTTP headers, and
`plainDate` and `plainTime` values, are not checked.

```tsp
model Widget {
  created_at: FoundryTimestamp; // ✅
  updated_at: utcDateTime; // ❌
}
```

### document-service-default

For an optional request property with a fixed service default, set the default in TypeSpec and
document it with the exact form "If omitted, the service defaults to ...". The Python emitter
documents that the client-side default is `None`, so an explicit statement of the service default
keeps callers from confusing client omission with service behavior. The rule reports optional
request properties and query parameters that have a default value but not that sentence.

```tsp
model ListDescendantsOptions {
  /** If omitted, the service defaults to false. */
  recursive?: boolean = false;
}
```

### document-numeric-range

SDK emitters do not show bound decorators as user-facing documentation, so request properties
repeat their effective range in the documentation. The rule reports request properties with
`@minValue`, `@maxValue`, `@minValueExclusive` or `@maxValueExclusive` whose documentation does
not state every bound. Numbers can use thousands separators, and a zero bound can be described in
words such as "positive" or "non-negative".

```tsp
model TraceOptions {
  /** Optional finite positive number of hours of trace history to analyze, up to 2,160. If omitted, the service defaults to 168. */
  @minValueExclusive(0)
  @maxValue(2160)
  lookback_hours?: float64 = 168;
}
```

### document-string-length

Request properties with `@maxLength` state the maximum length in their documentation, and also
the minimum when `@minLength` is greater than 1. A minimum of 1, which only rules out an empty
string, does not need to be stated.

```tsp
model Skill {
  @doc("The name of the skill, from 1 to 128 characters.")
  @minLength(1)
  @maxLength(128)
  name: string;
}
```
