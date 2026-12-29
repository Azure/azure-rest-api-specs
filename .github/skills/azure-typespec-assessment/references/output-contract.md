# Output Contract

## Assessment mode

`--assessment-mode full|fast` defaults to full. New artifacts persist
`assessmentMode`; missing mode in historical artifacts means full.
Full reports retain the existing dimensions and Guidelines evidence.
Fast reports present exactly REST, downstream SDK, and Documentation
Completeness, with direct canonical source links and explicit omissions.
Semantic facts/summaries and source association remain internal and complete.

Fast compliance is `status: not-assessed`, `skippedReason: fast-mode`,
with zero assessed intents/documents and exact applicable
`unassessedIntentIds` (excluding informational intents). Findings, judgments,
retrievals, blockers, and Guidelines provenance are empty. There is no
`compliance-search-evidence.json`; the index advertises null evidence paths.
Do not silently discard supplied Guidelines requests/results/judgments.
Runtime binding, successful phase provenance, canonical hashes and frozen
source association are mandatory in both modes. Only the trusted explicitly
fast index advertising null evidence can omit its materialization evidence hash.

## Agent workspace

Artifact comparison provenance must retain each role's exact API version and
source commit in `artifactComparisons`, compiler records, and the report
appendix. Preview-only services compare against the latest previous preview:
head projections when retained. If the selected previous version is missing
from head, preserve the planned head-source baseline and target selections,
`mode: new-api-version`, `classification: existing`, discovered version sets,
and baseline `availability: "unavailable-in-head"`. Omit baseline artifacts;
never compare historical base@oldVersion with head@target. Existing-version modifications
compare base/head at the same version. Do not equate no stable version with
skipped REST/downstream assessment, nor turn discovery or compiler failures
into contract absence. Semantic, Guidelines, and documentation dimensions remain
independently evidence-driven.

For an unavailable head baseline, REST/downstream have no project candidates
or inference and no no-impact conclusions. A wholly unavailable comparison has
`status: not-assessed`, `verdict: unknown`, `coverage: blocked` for both
compatibility dimensions and their safety summary. Semantic intents reuse the
target-only path with real base-to-head source evidence; absent before facts
are unknown, not proof operations were added or historically absent. Continue
Azure Guidelines (full only) and compiler-driven Documentation Completeness independently.
Available projects retain their findings and partial compatibility coverage.

Both top compatibility cards and detailed sections use exactly
`Not assessed: the baseline API version is not available in head.`
for a wholly unavailable scope, without zero-findings text or pass badges.
Mixed reports retain ordinary finding counts and project-scoped availability
notes. The appendix shows the selected version/head commit and explicitly says
the baseline was unavailable and not compiled. Other unknown/blocked cases do
not use this special wording.

After deterministic analysis, read
`agent-workspace\agent-index.json` and its referenced bounded
`model-input.json` exactly once. The index must remain compact and provides
exact assessed Semantic intent, informational Semantic intent, candidate,
inference-request, and Azure Guidelines request coverage.
It also provides the exact attached report-server command and required
localhost URL shape used after finalization, plus explicit process metadata
requiring the Agent to read startup output immediately without waiting for the
intentionally long-lived server to complete.
`agent-decisions.draft.json` is the structural template with intentionally
invalid unresolved placeholders; it is never a valid output. Read its schema
from `agent-index.json.requiredOutputs.schemas.agentDecisions` exactly once.
Resolve that path relative to the skill directory and do not search for it.

The bounded `model-input.json` and source-association input use compact JSON so
their persisted UTF-8 byte counts match the payloads measured by the input
budget guards. Compact serialization does not omit evidence or inference requests.

Phase provenance records the originating runtime and input/output content
hashes. Timestamp-only changes and byte-identical replacements are accepted;
changed content, missing successful phase records, and runtime mismatches are
rejected.

## Compact Agent decisions

New runs use `model-input.json.pipelineVersion: 2`, schema-version-2 judgment
decisions without source reviews, and sequential post-judgment
[source association](workflow/compliance-and-materialization.md) in the same AI
stage (`agent-workspace\source-association-input.json` ->
`agent-workspace\source-association-decisions.json` -> `source-association.json`).
Historical single-phase decision artifacts remain readable. Final source
selections are joined only after both steps validate their frozen hashes.
The source result records the decision file's content hash (including custom
decision paths); editing or removing that file requires source rematerialization.
The judgment schema permits REST/downstream decisions without `sourceReview`
in pipeline 2; historical single-phase judgments still require it.
Evidence sets retain declaration counts and canonical artifact references, not
repeated project-wide declaration ID lists. Shared Semantic owners retain
per-operation project scope when proposing sources.

Report model/type cards are scoped by project and API version, not just model
name. When findings select different declarations or revisions in one file,
their selected declarations and hunks are merged; same-named declarations in
different files remain separate complete diffs.
When a stored declaration excerpt is truncated, show its focused changed hunks
instead of an incomplete declaration diff. If compact contract labels hide a
change in requiredness, nullability, or constraints, retain its expected/actual
contract descriptions in the before/after table.

Write `agent-workspace\agent-decisions.json` conforming to
`scripts\agent-decisions.schema.json`. It contains only Agent-authored
summaries, REST/downstream choices, optional inference, four score signals and
rationale keyed by stable `catalogId`, fetched-document provenance and bytes,
extracted guidance, failed retrievals, compliance judgments, confidence, and
blockers. Do not repeat catalog metadata, query profiles, source/hunk IDs,
calculated totals/ranks/accounting, or final output wrappers. Guidance excerpts
omit declaration IDs. Each compliance judgment selects from its prefilled
intent-scoped qualified `declarationNames` and cites guidance by `catalogId`
plus section. The materializer requires every name to resolve to exactly one
canonical declaration ID within that owning intent.

Run `materialize-assessment-results.ts --work <work-directory>`. It verifies
canonical hashes and exact coverage/ownership; derives ranks, canonical
linkage, guidance applicability, and accounting; drops uncited excerpts; and
atomically writes the existing inference, evidence, and judgment formats. It
never fetches documents or invents provenance, evidence, or judgment.

`api-version-publication` and `api-version-wide-change` intents are excluded
from Agent coverage. The latter is identified by a `Versions` declaration, no
directly owned operation, and only version-transition/governance mappings, not
by an operation-count threshold. Guarded finalization adds them back as
deterministic informational Semantic intents with their canonical affected
operations. They do not require inference or Azure Guidelines decisions,
create findings, or receive
relationships from other findings.

## Azure Guidelines search evidence (full only)

The materializer writes `compliance-search-evidence.json` conforming to
`scripts\compliance-search-evidence.schema.json`. Preserve one unchanged query
profile per `complianceSearchRequests` item, then store one complete catalog
ranking and four shared fetched catalog documents, or an explicit
catalog-exhaustion blocker. The shared search records score components, retrieval
provenance, declaration applicability, relevant guidance, and failed
replacement attempts. Catalog descriptions select documents but never serve
as guidance.

## Optional inference

`model-input.json` contains `deterministicCoverage` for every Semantic review
unit and one `inferenceRequests` item per `unknown` hunk. Do not create
`inference.json` when the request array is empty.

After successful contract comparison, declaration- or operation-mapped hunks
without deterministic candidates are `no-impact`. Unsupported decorators or
customizations detected by `inferenceGapReason()` remain `unknown` even when
mapped; otherwise unclassified, completely unmapped hunks also remain `unknown`.

When requests exist, the materializer writes `inference.json` conforming to
`scripts\inference.schema.json`. Cover every request exactly once with
`candidates`, `no-impact`, or `blocked`. Inferred candidates must remain within
the request's IDs and allowed REST/downstream dimensions. They require final
Agent judgment like deterministic candidates.

## Agent judgment

The materializer writes one `assessment-judgment.json` conforming to `scripts\assessment-judgment.schema.json`:

```json
{
  "schemaVersion": 1,
  "semanticIntents": [
    {
      "reviewUnitId": "semantic-...",
      "title": "...",
      "summary": "..."
    }
  ],
  "restDecisions": [
    {
      "candidateId": "rest-...",
      "decision": "approve",
      "severity": "high",
      "rationale": "..."
    }
  ],
  "downstreamDecisions": [
    {
      "candidateId": "downstream-...",
      "decision": "reject",
      "rationale": "..."
    }
  ],
  "complianceDecisions": [
    {
      "reviewUnitId": "semantic-...",
      "applicableGuidance": [
        {
          "canonicalDocumentUrl": "https://...",
          "guidanceSection": "..."
        }
      ],
      "sourceChangeIds": ["source-..."],
      "hunkIds": ["hunk-..."],
      "declarationIds": ["declaration-..."],
      "decision": "applicable-fail",
      "title": "Widget does not use the documented resource template",
      "severity": "medium",
      "expected": "Exact fetched excerpt.",
      "actual": "Changed TypeSpec behavior.",
      "rationale": "..."
    }
  ],
  "overallConfidence": "high",
  "blockers": []
}
```

Coverage must be exact: one concise semantic result per supplied review unit,
one decision per supplied deterministic or inferred REST/downstream candidate,
and, in full mode, one Azure Guidelines decision per supplied compliance request. Applicable Azure Guidelines
decisions cite fetched guidance sections and synthesize their expected pattern.
Use `no-applicable-guidance` when search completed but no fetched section
governs the intent; in full mode, use `not-assessed` only for an incomplete or
blocked Azure Guidelines assessment. Fast always leaves compliance decisions empty.
All IDs and URLs must come from the bounded inputs or validated inference
output. Every `applicable-fail` decision must also provide a concise finding
title and `high`, `medium`, or `low` severity for structured assessment data.

Documentation Completeness is not part of the Agent judgment. The compiler
evidence records documentation presence for changed declarations. Assembly
checks only newly added operation, model, enum, and interface declarations and
creates a finding for every eligible declaration whose effective compiler document is
missing or empty. See the [documentation rules](document-quality.md).

## Final data

Guarded finalization joins Agent-confirmed decisions to complete facts and
changed-source evidence, validates the result, and atomically writes
`assessment.json` and `assessment.html`. The internal decision value `approve`
means “retain this detected candidate as a finding”; it never means API review
approval. Validation must reject duplicate, unknown, missing, unsupported,
incomplete, or success-shaped results.

Every confirmed REST finding must contain actual and expected behavior, rationale, severity, affected operation, deterministic evidence, and exact changed TypeSpec source. Every confirmed downstream finding requires the same fields plus an SDK symbol or cross-language definition ID. User-facing output must say detected or confirmed, never approved. Semantic items require title, summary, affected operations, and changed source.

In full mode, downstream SDK method and SDK type cards must not repeat `Changed TypeSpec`
source links. Keep that evidence in `assessment.json`, Semantic intents, and
the appendix; retain only related Semantic intent links in the cards.
Fast uses direct canonical TypeSpec source links instead of Semantic intent
anchors, because the Semantic presentation is omitted.
Method cards represent direct method changes only. Red impact links
are reserved for confirmed REST/downstream impacts and failed documentation
findings; guideline links are separate.
Downstream data and cards must not contain affected REST operations, HTTP
routes, REST-derived counts, or REST/downstream suppression records. Direct
method findings are assembled into `methodGroups`; type findings are assembled
directly into `typeImpacts` without consumer-method inventories or reference
paths.

HTML finding cards must not display `high`, `medium`, or `low` severity labels
or severity-colored borders. Severity remains available in `assessment.json`
for validation and machine consumers.

Dimension statuses are derived, not authored:

- semantic: `assessed` or `not-assessed`;
- REST/downstream: `passed`, `failed`, or `not-assessed`;
- Azure Guidelines: `passed`, `failed`, or `not-assessed`, derived from
  Semantic intent coverage and applicable fetched guidance in full mode;
  always `not-assessed` with `skippedReason: fast-mode` in fast mode;
- Documentation Completeness (`documentQuality`): `passed`, `failed`,
  `not-assessed`, or `not-applicable`, with `assessmentVersion: 5` and
  declaration/documented/missing coverage;
- safety scope: `rest-and-downstream-only`, never Azure Guidelines or document quality.

A blocked implemented dimension cannot pass. Documentation Completeness is
`failed` when one or more eligible newly added declarations lack a nonempty effective
compiler document, `not-assessed` when compiler evidence is incomplete,
`not-applicable` when no eligible newly added declarations are in scope, and
`passed` otherwise. Historical v1-v3 documentation-quality results remain
valid legacy data.
A completed Azure Guidelines search with no governing guidance is represented by an
intent-level `no-applicable-guidance` decision. It counts as assessed and does
not create a blocker. In full mode, `not-assessed` is reserved for missing evidence,
retrieval failures, blocked Semantic analysis, or otherwise incomplete
the Azure Guidelines assessment.

## HTML

Fast mode shows exactly three dimension cards/sections: REST breaking changes,
downstream breaking changes, and Documentation Completeness. Keep comparison,
findings, compiler provenance and limits, direct source links, and an explicit
notice that Guidelines work was skipped and is not a pass. Do not emit Semantic
or Guidelines cards/sections, fetched-guidance appendices, or dangling intent
anchors. The following five-dimension layout applies to full mode only.

`assessment.html` must show comparison identity, overall finding count with a
finding-based status icon, REST/downstream code-safety findings, semantic
intents, active Azure Guidelines status
and coverage, fetched guidance and changed TypeSpec, collapsed finding cards,
retrieval blockers, explicit Documentation Completeness status and coverage,
and complete provenance.
Overall code quality is a non-clickable summary card. The five dimension cards
follow in this order: Semantic intents, Azure Guidelines, REST breaking changes,
downstream breaking changes, and Documentation Completeness. Main sections with findings
precede those without findings; within each group, use the dimension-card order.
Semantic intents are information only, always in the no-findings group. Show an
information icon beside its title, with intent, operation, and action counts below;
do not display Pass, Fail, or N/A status tags for Semantic intents. Preserve the
recorded review state in JSON. The appendix remains last.
Each card's heading contains only its icon and title on the same line, not a
number or Pass/Fail/N/A text. Quality cards show the recorded finding count below
the heading. Overall sums REST, downstream, Azure Guidelines, and Documentation Completeness
findings, excluding intents. Preserve status icons, accessible labels, and colors.
Count underlying findings, not grouped operations, SDK methods, or guideline issue
cards. Exclude legacy downstream entries that only repeat approved REST findings.
HTML may present multiple findings in one guideline-issue
card only when their canonical guidance document-section sets and normalized
expected behavior are identical. Grouping is presentation-only: JSON findings
and stable finding anchors remain unchanged, shared expected behavior and
guidance are rendered once, and each affected Semantic intent retains its own
actual behavior, changed-code evidence, and human-readable intent link. The
card's affected-intent detail and JSON retain the underlying intent-level
finding cardinality. Matching titles alone must not cause grouping.
Immediately below the header, render a compact `Preview Notice` details element
that is collapsed by default. Its one-line summary should occupy approximately
46 pixels vertically. The expanded body must preserve the complete approved
two-paragraph disclaimer and use two columns on wide screens and one column on
narrow screens.
Present top-level assessment blockers only in the appendix under
**Potential limits**, not as a standalone main-report section. The appendix
must include a clickable pull request link when a PR number is available,
deriving the URL from `repository.remoteUrl` when no dedicated pull-request URL
is present. Escape all source- and Agent-controlled text.

All five dimensions share a heading, description, and right-aligned metadata.
Finding and intent cards share typography, right-aligned status/cause labels,
and collapsed-by-default summaries.

REST breaking findings are operation-first: operation identity, HTTP method,
path, version, and human-readable affected-intent links in the summary; a styled
`Contract area | Before | After` table; a highlighted
`Why this is breaking` callout. Preserve findings with unavailable operation
mapping in explicit fallback cards. Do not render
severity labels, severity-colored borders, or Changed TypeSpec links in these
cards.
Semantic operation cards use the same `Contract area | Before | After` table
and removal/addition styling. They reuse confirmed REST finding rows associated
with both the operation ID and current Semantic intent. If no fine-grained
confirmed row is available, they structurally compare normalized before/after
operation facts and render the narrowest changed parameter, request schema,
response status/body/header, paging, LRO, method, or path areas. Do not render
identical top-level summaries when a deeper changed path is available. If the
normalized comparison produces no changed contract row, omit the table and
render the unchanged outcome without a redundant duplicate statement.

All REST, Semantic operation, SDK method, and SDK type contract tables use the
same two-line contract-area cell: a human-readable area kind above the concrete
member name or path. Omit rows whose displayed before and after values are
identical; omit the table if no rows remain. Keep underlying findings and
evidence unchanged. SDK rows derive concise before/after values and location
from retained TCGC facts and method-to-type reference paths. Allowed SDK
locations are `(path)`, `(query)`, `(header)`, and `(body input)` beside
numbered caller inputs, with a `Return type (body output)` row. Constant headers
appear in a note, not the numbered caller inputs. Missing facts and locations
must be labeled unavailable, never inferred from a root-wide location union.
Do not render a
`model-property-removed` row when downstream judgment concludes that the member
was compatibly preserved by an explicit response model. Prefer concrete members
and concise recorded contract values; retain expected/actual prose when no
structured value is available.

Downstream cards are method-first, merging direct method changes with indirect
type causes, using target normalized method names. Show representative graph
paths with baseline/target roles only when verified raw evidence is explicitly
supplied. Keep unmapped confirmed types visible. Do not add enum-specific or
shared-cause banners; enum transitions remain in per-method evidence.

Semantic summaries expose static `Impacts (N)` links, counting REST, downstream,
and failed documentation targets. Failed documentation links use the existing
red impact style and retain stable finding destinations. Passing, incomplete,
and appendix navigation links are not failure impacts. Guideline links are
separate. Relationship labels and
backgrounds do not toggle the card; anchors reveal their target's enclosing
details. On expansion, complete Changed TypeSpec source appears first and is
expanded. Affected operations follow in a collapsed group: at most ten operation
cards, followed by compact descriptions retaining every remaining operation ID,
HTTP method, version, and path.

Azure Guidelines summaries retain the gap and affected-intent links. The body
contains two full-width sections: Expected (distinct expected text and official
references/examples) and Actual (each finding's recorded diff once, source
links, and non-duplicate actual explanation). Grouped findings retain per-intent
anchors. Do not duplicate these sections with a comparison table or a second
source-evidence block. Preserve pass/fail/not-assessed and no-applicable-guidance
states without severity labels.

Use **Documentation Completeness** for this dimension's heading,
summary/navigation labels, and failed impact prefix
(`Documentation Completeness: ...`).
The subtitle states that the check covers compiler-resolved documentation
presence only and never compares text with code. Keep the internal
`documentQuality` key and existing section/finding anchors.

Keep the summary card and main-section coverage to the finding count and checked
declaration count, for example **0 findings** and **9 declarations checked**.
Do not include unassessed counts or partial-review wording in the overview.
Display Documentation Completeness as **Pass** when no findings are recorded and **Fail**
otherwise; Overall code quality similarly passes only when no main dimension has
findings. These display statuses do not imply complete coverage or alter recorded
assessment statuses. Label unavailable legacy assessment counts explicitly instead
of inventing zero. Full coverage and documentation blockers remain in
`assessment.json`, not the HTML.

The main documentation section contains only missing-document finding cards and
compact coverage. Do not render Documentation Completeness details in the
appendix. Each finding shows declaration identity, the exact bounded TypeSpec declaration
source, missing-document evidence, the suggested addition, and the compiler
source location.
Escape every string and do not fabricate replacement prose or new judgment
fields. Omit documented declarations, incomplete scopes, and detailed coverage
from HTML; complete presence facts and blockers remain in `assessment.json`.

`renderReportSections` returns main `html` and an empty `appendixHtml` for
compatibility. The general report appendix remains unchanged. Hash navigation opens
all enclosing details for appendix, finding, and intent links. Failed documentation
links contribute to semantic `Impacts (N)` but never to scoped REST/downstream safety.
Recorded documentation findings participate in overall code quality; coverage
limitations remain recorded in the assessment data.
