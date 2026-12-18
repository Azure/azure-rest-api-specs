# Java Data-Plane Naming

Load for confirmed Java data-plane targets through the [naming dispatcher](naming-conventions.md), in either authoring or read-only review. Java management (`com.azure.resourcemanager.*`) libraries are not covered; do not apply these rules to them. These rules describe generated Java names, not REST wire names.

Sources: [Java Azure SDK Design Guidelines](https://azure.github.io/azure-sdk/java_introduction.html) (Naming Patterns, Namespaces, Service Clients, Service Methods, Model Types, Enumerations) and the Java generator's [namer](https://github.com/microsoft/typespec/blob/main/packages/http-client-java/generator/http-client-generator-core/src/main/java/com/microsoft/typespec/http/client/generator/core/preprocessor/namer/CodeNamer.java). Where guidance and a shipped Java API differ, preserve the shipped API. A specification name before an example marks an existing Java data-plane override.

Use the TypeSpec diff, declarations, documentation, existing Java customizations, the released Java API (Maven artifact or APIView), and generated output as naming evidence. Java customizations may live in `client.tsp`, a Java-only file such as `java-client.tsp`, or a Java-only project such as `sdk-java-*/client.tsp`; read every customization file the entrypoint loads.

## Emitter Defaults Before Overrides

Check the project's emitter version, then account for what the Java generator already does:

- Splits names on `_`, `-` and spaces, then PascalCases types and clients and camelCases members by changing only the first letter of each part. It does not re-case acronyms inside a part: `resourceID` stays `resourceID`, and a property named `TTL` becomes `tTL`.
- Generates enum and expandable-enum members in UPPER_SNAKE_CASE, spelling leading digits as words.
- Appends a role suffix to reserved names: `Model` for types, `Client` for clients, and `Property`, `Parameter`, `Method` or `Operation` for members. The reserved list covers Java keywords, boxed primitives, `Object`, `String`, `Date`, `OffsetDateTime`, `Duration`, `Period` and `Stream`; type and client names also reserve azure-core names such as `Host`, `Get`, `Put`, `Post`, `Patch`, `Delete`, `Headers`, `Fluent`, `Immutable` and `Override`.
- Generates JavaBean accessors: `getX` and `setX`, and `isX` for booleans.
- Prefixes long-running operation methods with `begin`.

If the defaults already produce the intended name, do not add an override. Add one when a default produces a name these rules reject, such as `tTL`, `getResourceID()` or `ObjectModel`. An ordinary `clientName` value still passes through these conversions. Without generated API evidence, keep the effective name unverified.

## Acronyms and Compound Words

| Applies to                     | Guidance                                                                          | Examples                                                                                                                                                                                                                 |
| ------------------------------ | --------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Acronyms of any length         | Treat as words and never fully uppercase: `Ip`, `Id`, `Url`, `Api`, `Http`, `Ttl` | Guidelines: `getHttpConnection()`, `getUrlName()`; `resourceID` -> `resourceId`                                                                                                                                          |
| Commonly combined words        | Use the combined spelling: `hostname`, `username`                                 | Batch `userName` -> `username`                                                                                                                                                                                           |
| Service-specific abbreviations | Expand only with verified meaning; keep widely known `Http` and `Url`             | Document Intelligence `docTypes` -> `documentTypes`; Key Vault Certificates `upns` -> `userPrincipalNames`; Batch `VMExtension` -> `VirtualMachineExtension`; Foundry `ModelSamplingParams` -> `ModelSamplingParameters` |
| Ambiguous short names          | Qualify an identifier that could be confused                                      | DevCenter `Schedule.type` -> `scheduleType`                                                                                                                                                                              |

Java acronym casing conflicts with the Go profile (`userID`, `CiscoACI`). Never copy Go or C# overrides into Java scope. When an unscoped or multi-language override introduces an uppercase acronym, report its effect on Java and propose narrowing the scope.

## Types

- Names must be unambiguous in the library's single `models` package. Prefix generic names with verified service or feature context: Key Vault Certificates `Contact` -> `CertificateContact` and `JsonWebKeyType` -> `CertificateKeyType`, DevCenter `Schedule` -> `DevBoxSchedule`, Batch `ContainerType` -> `BatchContainerType`.
- Avoid simple names of `java.lang` types that the generator does not escape, such as `Error`, `Exception`, `Thread`, `Record` and `Process`: Key Vault Certificates `Error` -> `CertificateOperationError`.
- Prefer a deliberate domain name to a generated `Model` or `Property` suffix.
- Do not prefix interface names with `I`.

## Clients and Methods

- Name clients so that `<Name>Client`, `<Name>AsyncClient` and `<Name>ClientBuilder` read naturally. Override a client name only to match the shipped or cross-language name: Key Vault Certificates `KeyVault` -> `CertificateClient`.
- When operations land on a flat client, use verb plus noun: `create<Noun>`, `get<Noun>`, `list<Nouns>`, `update<Noun>`, `replace<Noun>`, `delete<Noun>`, `<noun>Exists`. Prefer `list` to `getAll`. Example: Foundry `DataGenerationJobs.get` -> `getGenerationJob`.
- Do not start a long-running operation name with a verb that `begin` duplicates: Document Translation `startTranslation` -> `translation` generates `beginTranslation`.
- Name request models after their operation with `Options`: Document Intelligence `BuildDocumentModelRequest` -> `BuildDocumentModelOptions`. If the Java library already uses `<Operation>Options` for optional-parameter bags, name the body model `<Operation>Parameters` instead: Batch `BatchPoolCreateOptions` -> `BatchPoolCreateParameters`.
- TCGC detects duplicate names case-sensitively, but the generator lowercases the first letter of method names. Resolve a collision with a distinct noun or `@@clientLocation`, not with a case-only spelling.

## Booleans, Timestamps and Durations

| Applies to | Guidance                                                                                  | Examples                                                                                                                                              |
| ---------- | ----------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| Boolean    | Name the state so the accessor reads `is<State>()`; do not borrow C#'s `IsEnabled` rename | Content Understanding `enableSegment` -> `segmentEnabled` (`isSegmentEnabled()`), `enableFormula` -> `formulaEnabled`                                 |
| Timestamp  | Use `On`: `createdOn`, `startsOn`, `expiresOn`                                            | Document Intelligence `createdDateTime` -> `createdOn`, `expirationDateTime` -> `expiresOn`; Document Translation `createdDateTimeUtc` -> `createdOn` |
| Duration   | When Java maps the value to `java.time.Duration`, drop the unit suffix                    | Content Safety `durationMs` -> `duration`                                                                                                             |

Keep a verified unit in the name of a count that stays numeric.

## Enums

- Do not add overrides only to uppercase members; the generator already does.
- Rename members whose values are not readable identifiers: Load Testing `TimeGrain.PT5S` -> `FiveSeconds` generates `FIVE_SECONDS`.
- Give inline string-literal unions a named type; see [companion mappings](#companion-mappings-report-only).

## Preserve Shipped Names

Use the TypeSpec diff to find candidates, but a new declaration may already have a shipped Java name, especially in a Swagger-to-TypeSpec migration. Preserve names shipped in any Java release, including previews, and restore an unintentionally changed shipped name instead of inventing a third: Queue `StorageErrorCode` -> `QueueErrorCode`, `Queue.receiveMessages` -> `dequeue`. Use the released Maven artifact or APIView as evidence; API version status alone does not show whether a Java name shipped. If evidence is missing or conflicting, block only that decision.

## Use Java-Scoped Overrides

Propose `clientName` overrides with scope `java`, for example `@@clientName(Contact, "CertificateContact", "java");`. Combine scopes (`"csharp,java"`) only when every listed language should get the same name. Put Java overrides where the project keeps its Java customizations, target real TypeSpec declarations, and do not rename the source declaration. `@@clientName` does not change wire or XML names; fix those in the specification (for example with `@Xml.name`).

## Companion Mappings (report only)

Java renames often need a non-naming customization. Report these alongside the naming decision. The [apply workflow](apply.md) does not write them; route them to the existing customization workflow.

| Situation                      | Java mapping                                                                                                                                                                                                               | Example                                                                                    |
| ------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------ |
| Package                        | Java emitter `namespace` option in `tspconfig.yaml` (or a Java-scoped `@@clientNamespace`): `com.azure.<group>.<service>[.<feature>]`, all lowercase without separators, with the group from the guidelines' approved list | `com.azure.ai.contentunderstanding`                                                        |
| Numeric duration with a unit   | Alternate to a `duration` encoded in the same wire unit, then rename without the unit                                                                                                                                      | Content Safety `durationMs` -> `duration`                                                  |
| String-literal or inline union | Declare a named union and alternate the property to it so Java gets a named `ExpandableStringEnum`                                                                                                                         | Foundry `OpenAI.InputFidelity` -> `InputFidelityExpandable`                                |
| Java-native types              | Java-scoped `@@alternateType`: `utcDateTime` for timestamps (`OffsetDateTime`), `Record<string>` for prefixed header collections (`Map<String, String>`), `int64` for byte counts                                          | File Share `AccessPolicy.expiry`, `MetadataHeaders.metadata`, `ShareStats.shareUsageBytes` |
| Handwritten Java wrapper       | `Access.internal` on the wrapped operation; `Access.public` plus `@@usage` for models the wrapper exposes                                                                                                                  | Foundry `ListAgentInsightsOptions`                                                         |
| Shipped Java client layout     | `@@clientLocation(..., "java")`                                                                                                                                                                                            | Queue `clear` -> `Messages`, `deleteMessage` -> `MessageIds`                               |
| Unsupported in Java            | `@@scope(..., "!java")` with a stated reason                                                                                                                                                                               | Foundry `VoiceAgentWebSocket.connectVoiceAgent`                                            |

This profile covers naming decisions. Type conversions, visibility, client layout and scope changes are companion recommendations, never automatic consequences of a naming finding.
