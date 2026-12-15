# Foundry TypeSpec Review Rules

Use these rules as review heuristics when assessing TypeSpec changes under `specification/ai-foundry/data-plane/Foundry/`. They were distilled from historical Foundry review feedback, not from a normative specification. Verify each concern against the actual service contract, generated SDK impact, and current repository patterns; do not report a heuristic as a defect without evidence in the change.

Cite rules by ID (for example, `FTR-WIRE-01`). Evidence references such as "`pr-43961.md` rule 5" point to the numbered rule in that file, and "caveats" points to its Caveats section. Each evidence file is an automated summary of one PR, frozen at the recorded PR head; statements in it about the extraction, evidence units, or tests run describe that summarization, not the PR.

## Repository-wide guidance

These rules extend the repository-wide review guidance rather than restating it. Apply that guidance alongside them:

- [`typespec-review.instructions.md`](../../../../../../.github/instructions/typespec-review.instructions.md): breaking changes across versions (section 2.1), enums and extensible unions (2.4), data-plane operation templates (2.7), and client customizations (2.8).
- [`enum-best-practices.md`](../../../../../../.github/skills/azure-api-review/references/enum-best-practices.md): extensible versus closed unions.
- [`data-plane-resource-modeling.md`](../../../../../../.github/skills/azure-api-review/references/data-plane-resource-modeling.md): stable-version compatibility and versioning decorators.
- [`data-plane-lro-and-paging.md`](../../../../../../.github/skills/azure-api-review/references/data-plane-lro-and-paging.md): status monitors, polling links, and paging.
- [`naming-conventions.md`](../../../../../../.github/skills/azure-api-review/references/naming-conventions.md): naming and description quality.

Documentation presence and route documentation style are covered by linting and the [`foundry-route-doc-check`](../skills/foundry-route-doc-check/SKILL.md) skill.

## Review approach

- **FTR-REV-01** Review the full change surface. For changes to models, routes, or names, consider related `client.tsp` customizations, emitter metadata, generated-language naming, documentation, and compatibility projections. (`pr-47071.md` rules 1-2; `pr-46314.md` rules 1-5)
- **FTR-REV-02** Keep related declarations synchronized when removing or relocating an operation/model, including naming, access, metadata, and route/customization entries. (`pr-46418.md` rule 1; `pr-47071.md` rule 2)
- **FTR-REV-03** Build operations, jobs, pagination, errors, and service declarations on the shared patterns in `src/common/servicepatterns.tsp`, retaining their API-version and error contracts, rather than a locally divergent contract. Use `@list` only for operations that are actually paginated. (`pr-43961.md` rule 5; `pr-46314.md` rule 2)
- **FTR-REV-04** Weigh evidence carefully: reviewer guidance is not equivalent to an independently verified test. Author-reported validation, bot status, merge status, and empty approvals do not establish that a design is correct. (`pr-46316.md` caveats; `pr-47719.md` caveats)

## Contract and compatibility

- **FTR-WIRE-01** Append new variants to established unions, such as `VoiceAgentClientEvent` and `VoiceAgentServerEvent` in `src/voice-agents/protocol.tsp`, after existing members rather than inserting them, so generated SDK ordering stays stable. Likewise append new model properties where possible so positional constructor or factory arguments in generated SDKs do not shift. (`pr-46672.md` rules 1, 5)
- **FTR-WIRE-02** Beyond the repository-wide breaking-change rules, check SDK-visible compatibility: making a discriminator required can reject existing payloads that omit it, and altering pagination can remove generated paging overloads. (`pr-46672.md` rule 2; `pr-47619.md` rule 1)
- **FTR-WIRE-03** Keep REST contract names and shapes service-accurate. Address language-specific SDK names, grouping, alternate types, and compatibility exceptions with language-scoped customizations in the per-SDK entry points (`src/sdk-*/client.tsp`) rather than changing the wire schema to solve an SDK-only concern. Keep SDK-only preservation and customization decorators there, not on REST-route declarations, and use parameter-level customization only when necessary. (`pr-43961.md` rules 3, 6; `pr-47714.md` rule 1; `pr-47793.md` rule 1; `pr-47303.md` rule 1; `pr-45805.md` rule 3; `pr-46063.md` rule 4)
- **FTR-WIRE-04** Model polymorphism explicitly when consumers need to distinguish payload shapes: use a discriminated base and typed variants, retain subtype discriminator literals, avoid redundant inherited properties, and allow unknown future string values when the contract is extensible. (`pr-46314.md` rules 1, 4; `pr-46316.md` rules 1, 3; `pr-46672.md` rule 2)
- **FTR-WIRE-05** Use distinct types when codes represent different semantic domains (for example, lifecycle reasons versus operation or aggregate-job status). Do not combine them merely because their wire values look similar. (`pr-46316.md` rule 2)
- **FTR-WIRE-06** Choose collection shape from the contract: named properties for fixed fields, dictionaries for dynamic uniform key/value maps, and arrays when entries may repeat or carry their own metadata. (`pr-46314.md` rule 3; `pr-47272.md` rule 1)
- **FTR-WIRE-07** During refactors, preserve existing optionality, length/range constraints, defaults, and documented values unless the service contract intentionally changes. (`pr-46316.md` rule 3; `pr-43961.md` rules 1, 2, 4; `pr-47719.md` rule 1)
- **FTR-WIRE-08** Model omission, explicit `null`, defaults, and update/no-change semantics separately when the service distinguishes them; do not infer one behavior from another. (`pr-45984.md` rule 4)
- **FTR-WIRE-09** Unions are extensible by default, and a closed union needs a documented contract rationale (see `enum-best-practices.md`). The input-only feature opt-in key unions in `src/common/servicepatterns.tsp` (`AgentDefinitionOptInKeys`, `FoundryFeaturesOptInKeys`) are deliberately closed, as their suppression justifications document; keep them closed rather than widening them with `string`. (`pr-43961.md` rule 7; `pr-46316.md` rule 1)
- **FTR-WIRE-10** Treat request and response representations independently. Select schemas and media types for each direction based on actual service support rather than mirroring the request shape. (`pr-45805.md` rule 2)

## TypeSpec and SDK-facing design

- **FTR-SDK-01** Keep documentation consistent with declarations: documented values, bounds, and defaults must agree with declared types and decorators, and public docs should explain behavior, valid values, and context. (`pr-43961.md` rules 1, 2; `pr-46672.md` rule 4; `pr-46530.md` rule 1)
- **FTR-SDK-02** Declare defaults and constraints only when supported by service behavior. A default must be fixed server behavior, not a dynamically derived value. Do not invent bounds; keep documented limits consistent with the declarations. (`pr-43961.md` rule 2; `pr-47719.md` rule 1; `pr-46925.md` rule 1)
- **FTR-SDK-03** Document serialized structured query parameters, including required URL encoding and whether caller-supplied values override server defaults. (`pr-46433.md` rule 2)
- **FTR-SDK-04** Choose aliases versus models based on generated SDK intent: aliases can support spread-only reuse without introducing a model type; use models or inheritance when consumers need a reusable SDK hierarchy or specialization. (`pr-46672.md` rule 3 and caveats)
- **FTR-SDK-05** Reuse imported/upstream declarations only where their contract matches. Omit or replace incompatible fields, but do not redeclare fields already supplied by an authoritative imported model. (`pr-47071.md` rule 1)
- **FTR-SDK-06** For asynchronous operations returning `Operation-Location`, document the related polling/status-monitor operation and how clients use it; structural LRO requirements are in `data-plane-lro-and-paging.md`. (`pr-39565.md` rule 1)
- **FTR-SDK-07** Keep concrete operations within the intended service interface; a namespace-level operation can unintentionally emit a root `POST /`. (`pr-46247.md` rule 1)
- **FTR-SDK-08** Treat request-body parameter names as potentially SDK-visible method arguments; choose descriptive names and check language-specific naming behavior. (`pr-43961.md` rule 6; `pr-46314.md` rule 5)

## Scope and uncertainty

- **FTR-SCOPE-01** Language-specific mappings, renames, alternate types, visibility, paging options, and manual SDK entries are scoped customization decisions, not universal REST/TypeSpec rules. (`pr-47619.md` rule 1; `pr-47135.md` rule 1; `pr-47575.md` rule 1)
- **FTR-SCOPE-02** Duration, timestamp, dictionary, and shared-type mappings depend on the wire contract, emitter, and toolchain; verify the specific case rather than generalizing. For time values, use the `src/common/servicepatterns.tsp` scalar that matches the wire encoding (`FoundryTimestamp` for Unix-epoch seconds, `FoundryDurationSeconds` or `FoundryDurationMilliseconds` for integer durations) and plain `utcDateTime` or `duration` otherwise. (`pr-46672.md` rule 6; `pr-47272.md` rule 1; `pr-43961.md` caveats; `pr-46314.md` caveats)
- **FTR-SCOPE-03** Preview/GA promotion, API-version changes, and removals require service- and release-specific compatibility analysis. (`pr-46830.md`; `pr-46404.md`; `pr-46423.md`)
- **FTR-SCOPE-04** Compatibility decisions are API-version-specific: do not assume legacy request fields must always remain, nor that preview migrations can discard old contracts; verify supported consumers and version guarantees. (`pr-46247.md` rule 4; `pr-47330.md` rule 2)
- **FTR-SCOPE-05** Job resource shape changes (for example, separating submitted inputs from persisted resource properties), replacement SDK names, and preservation of legacy client names are scenario-specific; document migration paths where applicable. (`pr-46955.md` rules 1-2; `pr-47378.md` rule 1)

## Finding-writing checklist

For each potential finding, state the rule ID, the affected TypeSpec element, the concrete contract or SDK consequence, and why the change causes it. Cite the applicable source/spec evidence. Separate confirmed behavior from assumptions, and omit findings that rely only on historical examples or author-reported checks.
