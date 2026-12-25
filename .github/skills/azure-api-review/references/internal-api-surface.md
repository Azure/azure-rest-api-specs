<!-- NOTE: This comment is for file maintainers only and is not rendered.
     Upstream alignment: 2026-12-17
     Derived from: public specs repo policy. Related upstream guidance:
       - Azure Developer Experience docs: design/api-specs-pr/api-versions-and-branches
         (https://eng.ms/docs/products/azure-developer-experience/design/api-specs-pr/api-versions-and-branches) -->

# Internal-Only API Surface (API-INTERNAL-IN-PUBLIC)

A property, operation, model, or enum value that only Microsoft-internal callers or
private-preview customers may use **MUST NOT** appear in the public specs repo, on `main` or any
other branch. Everything in this repo is public: its OpenAPI output and the REST API reference
documentation are published to every customer.

- **Rule ID:** `API-INTERNAL-IN-PUBLIC`
- **Severity:** Blocking

This rule is repository policy, not a quotation of an upstream guideline. It applies
[APIVER-PRIVATE-IN-PUBLIC](api-version-lifecycle-and-branches.md) to individual API elements
instead of whole API versions.

## Signals

Flag an element when its documentation, examples, or the pull request discussion say that only
internal callers or private-preview customers can use it, for example "for internal use only",
"only Microsoft services set this", or "first-party only".

These are not internal-only:

- A read-only property that the service sets and every customer can read.
- An element that is public in the REST API but customized for an SDK, such as a REST operation
  that an SDK makes internal behind a convenience method. Judge the REST contract, not the SDK
  surface.

## SDK-only hiding is not a fix

Language-scoped SDK customizations change only what an SDK generates. The element stays in the
public spec, its OpenAPI output, and the REST API documentation. Never suggest them as the
remedy, and flag a pull request that uses them to hide internal-only surface:

- TypeSpec: `@@access(..., Access.internal, "<language>")` or `@@scope(..., "!<language>")` in
  `client.tsp`.
- OpenAPI: SDK generation directives in `readme.<language>.md` files.

## Fix

Remove the element and its examples from the public spec. If internal callers need a spec for
it, keep that spec in the private specs repo.

A public request can't carry a property that the public spec doesn't define. When that matters,
for example when a customer's GET-then-PUT round trip would drop an internally set value, the
service must preserve the internal value itself. It is not a reason to publish the property.
