# JavaScript Name Collisions

Load for confirmed JavaScript/TypeScript SDK targets, ARM or data-plane, through the [naming dispatcher](naming-conventions.md). This profile covers ARM common-types name collisions and emitter suffixes, not general JavaScript naming.

For ARM TypeSpec, same-named service models and imported ARM common-types models are an actionable JavaScript naming collision as soon as both declarations are identified in the TypeSpec source. Report the conflict and recommend a JavaScript-only rename for one side; do not wait for SDK generation or require generated output to prove the issue. A suffix such as `_1` is a possible emitter symptom, not a prerequisite.

Emitter suffix behavior is described by the [TypeScript emitter's locally unique naming helper](https://github.com/Azure/typespec-azure/blob/main/packages/typespec-ts/src/modular/helpers/naming-helpers.ts) and its [model and enum emission](https://github.com/Azure/typespec-azure/blob/main/packages/typespec-ts/src/modular/emit-models.ts). These references explain possible generated symptoms; inspecting generated output is not a prerequisite for reporting a TypeSpec common-types collision.

## Investigate, Do Not Infer

- Identify collisions directly from TypeSpec: a real service model and a referenced/imported model under `Azure.ResourceManager.CommonTypes` with the same effective SDK name (commonly the same short model name) are sufficient evidence. Cite both declarations and report the naming issue immediately, even when generated SDK output is unavailable.
- Treat a generated name such as `Widget_1` as a possible symptom, not as an explicit TypeSpec suffix or required proof of the ARM common-types collision.
- Do not infer the suffix source from `_1` alone. The suffix may also be local, enum-member-only, or produced for a synthesized declaration. Conversely, do not assume every ARM common-types collision has a numeric suffix.
- For suffixes without an identified TypeSpec model collision, trace the symbol to its source before recommending a fix; a suffix alone may refer to a local helper or enum member. Do not require generation as part of a read-only review.
- In read-only review, report findings and recommendations without editing files. Keep any unverified emitter result clearly labeled as unverified; it does not block reporting a source-level ARM common-types collision.

## Resolve Only Confirmed Problems

- Establish the compatibility baseline from the Azure JavaScript SDK source in [Azure/azure-sdk-for-js](https://github.com/Azure/azure-sdk-for-js), using the GitHub release tag corresponding to the service package and release under review. Identify the package and its release version, then locate and inspect that version's tag and public source/API exports (including preview releases). Do not use the npm package as the naming baseline.
- Preserve names present in the tagged public API unless an intentional breaking rename is explicitly authorized. Preview status alone does not determine whether a name shipped.
- For a confirmed ARM common-types name collision, determine which side is the existing JavaScript public type:
  - If the existing SDK exposed the service's real model, preserve that real model's shipped name and add a JavaScript-only override to rename the newly introduced or conflicting ARM common-types model.
  - If the existing SDK already exposed the ARM common-types model, preserve that common-types name and add a JavaScript-only override to rename the real service model.
- Use `@@clientName` only on the real TypeSpec declaration that must change. It may target a service model or a common-types model when that common-types declaration is the actual conflict owner. For example, if the service model is shipped, use `@@clientName(Azure.ResourceManager.CommonTypes.Widget, "CommonWidget", "javascript");` for a newly introduced common-types type. If the common-types model is shipped, use `@@clientName(Microsoft.Contoso.Widgets.Widget, "ContosoWidget", "javascript");`.
- Give a concrete, descriptive candidate name for the side that should be renamed; do not stop at saying to investigate or asking for generated output. If the corresponding GitHub release tag cannot be established, still report the source-level collision and give a candidate for the newly introduced side, while explicitly marking which side must retain its name as pending compatibility verification. Do not claim the candidate was applied or generated output verified.
- Do not rename both sides, blindly rename by declaration kind, or rename an emitter-synthesized symbol. Name the replacement after its semantic role, not after the `_1` emitter suffix. Verify existing overrides and the project entrypoint. Preserve wire names and other languages.
- For any confirmed undesirable public collision, propose a specific resolution only after establishing the declarations, semantics and compatibility. A merge or removal requires evidence and separate authorization for source changes. Preserve wire names and other languages.
- Never invent a TypeSpec target for an emitter-synthesized symbol or recommend blindly renaming, merging, or deleting a declaration. If the owner or cause is uncertain, report it for investigation. Keep proposed fixes separate from applied customizations and verified generated names.
