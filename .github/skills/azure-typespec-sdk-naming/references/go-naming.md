# Go Acronym Naming

Load for confirmed Go targets, ARM or data-plane, through the [naming dispatcher](naming-conventions.md). Use the TypeSpec diff, declarations, documentation, existing `client.tsp` customizations, supplied same-package Go SDK API baselines, and documented emitter conversions as naming evidence.

Source: [Go initialism conventions](https://go.dev/wiki/CodeReviewComments#initialisms). Apply the following checks in order.

## Preserve Shipped Names

Use the TypeSpec diff to identify candidate additions, but do not assume a newly added declaration represents a new Go API name: it may already exist in the SDK, for example during a Swagger-to-TypeSpec migration.

Preserve shipped Go names and their overrides, including names shipped in preview releases. Allow casing corrections for names confirmed unshipped, even when their TypeSpec declarations already exist. Preview or stable API status alone does not establish whether a Go name has shipped. Use supplied release evidence; if it is missing or conflicting, block only the affected naming decision rather than guessing.

When Go is newly enabled for an existing TypeSpec project, set the audit scope to the complete SDK-visible surface rather than limiting it to declarations changed in the current diff. Existing TypeSpec declarations do not establish that their Go names have shipped.

## Follow Related Names

For each new or confirmed-unshipped name, inspect related models, operations, properties, parameters, and enum/union members in the TypeSpec project. Use existing `clientName` overrides that apply to Go before the declaration's spelling.

Build an explicit candidate inventory of every new or confirmed-unshipped SDK-visible model/type, operation, property/member, parameter, and enum/union member in scope. Inspect each target declaration's `@doc` and directly related documentation in the same TypeSpec project before concluding its Go casing; do not report no findings until every candidate has been checked.

- Existing `FooAbcOperation`: keep new `BarAbcOperation`, not `BarABCOperation`, when `Abc` has the same meaning.
- Existing union member `Tpm` has a Go override of `TPM`: use `TPMTransition` for a new related member `TpmTransition`.

Match the same term and meaning, not an unrelated substring. If the TypeSpec evidence is missing or conflicting, ask rather than guess.

Use naming evidence in this order: the target declaration and its local documentation; related declarations and Go-scoped overrides in the same TypeSpec project; then supplied release or API evidence for the same Go SDK package. Do not assume the SDK repository is available. Code from other SDK packages may corroborate a term already established by local evidence, but must not determine the proposed name on its own.

## Uppercase Acronyms in Other New Names

Otherwise, uppercase confirmed acronym components in new or confirmed-unshipped Go names. Confirm their meaning and intended casing from TypeSpec documentation, including deliberately mixed-case product terms, then translate those acronym components to Go identifier casing. Do not guess expansions or change letters inside ordinary words.

| TypeSpec target           | Go `clientName`           |
| ------------------------- | ------------------------- |
| `ControllerType.CiscoAci` | `CiscoACI`                |
| `AFDDomainMtlsParameters` | `AFDDomainMTLSParameters` |
| `userId` parameter        | `userID`                  |
| `recordAcsId` parameter   | `recordACSID`             |

This profile covers acronym casing only. Do not borrow C# transformations such as changing `enabled` to `IsEnabled`.

## Use Go-Scoped Overrides

When an unshipped name needs different Go casing, propose a `clientName` override with scope `go`, for example `@@clientName(ControllerType.CiscoAci, "CiscoACI", "go");`. Target real TypeSpec declarations; do not invent targets for synthesized names.

Review model/type and property/member names independently. If both require correction, use separate Go-scoped overrides for each TypeSpec target; an override for one declaration does not rename another.

Do not rename the TypeSpec declaration just to change its Go spelling. Preserve other-language customizations, and skip overrides that merely repeat an unchanged name. Report the TypeSpec target, proposed Go name, and supporting declaration or override. Keep proposed names separate from verified generated names.
