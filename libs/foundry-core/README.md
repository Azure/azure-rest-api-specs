# Foundry Core TypeSpec library

`@azure-tools/typespec-foundry-core` provides shared TypeSpec definitions in the
`Microsoft.Foundry.Core` namespace. The library currently includes a narrow set
of generic, reusable building blocks ported from the Azure AI Foundry data-plane
spec:

- **Scalars** (`lib/scalars.tsp`) — `FoundryTimestamp`, `FoundryDurationSeconds`,
  `FoundryDurationMilliseconds`
- **Pagination** (`lib/pagination.tsp`) — `AgentsPagedResult`,
  `PagedResultWithNextLink`, `CommonPageQueryParameters`, and the individual
  page query parameter aliases
- **Errors** (`lib/errors.tsp`) — `AzureRangeErrorResponse`
- **Foundations** (`lib/foundations.tsp`) — `FoundryDataPlaneApiVersionParameter`,
  the preview header aliases, and the low-level `Foundations.Operation` /
  `Foundations.PreviewOperation` signatures
- **Jobs** (`lib/jobs.tsp`) — `JobStatus`, `JobLike`, job response envelopes, and
  the `StandardOperations` job lifecycle templates (`PostJob`, `QueryJobStatus`,
  `ListJobs`, `CancelJob`, `DeleteJob`, and their `*Preview` variants)

OpenAI/agent-specific patterns, feature opt-in unions, job source models, and
other service-specific types remain in the spec for now and are candidates for
a later migration pass.

## Lint rules

The library's linter checks the Foundry data-plane API patterns, such as route
and property naming, the shared operation, pagination and job templates,
preview opt-in keys, extensible response values, `FoundryTimestamp`, and the
documentation of defaults and limits. A project opts in by extending the
`data-plane` ruleset in its `tspconfig.yaml`, after the Azure rulesets, because
the ruleset also sets Foundry-specific casing and replaces selected Azure Core
and client-generator checks with wrappers that skip OpenAI-only declarations:

```yaml
linter:
  extends:
    - "@azure-tools/typespec-azure-rulesets/data-plane"
    - "@azure-tools/typespec-foundry-core/data-plane"
```

The Foundry data-plane specification is the only project that enables the
rules. See [Foundry Core lint rules](docs/linter.md) for each rule, its scope,
and how to handle intentional exceptions and pre-existing declarations.

## Development

From the repository root:

```bash
pnpm install
pnpm --filter @azure-tools/typespec-foundry-core build
pnpm --filter @azure-tools/typespec-foundry-core test:ci
```

**No build is required to use or edit the library in this repository.** Workspace
JavaScript imports resolve directly to `src/index.ts`; Node 24 executes the
TypeScript through native type stripping. Keep source imports as `.ts` and use
erasable TypeScript syntax. No loader, watch process, or generated JavaScript is
needed during development.

The build type-checks with `tsc --noEmit`, then runs
`tsp compile . --import @typespec/library-linter --warn-as-error`, also without
output. Library linting and warnings-as-errors apply only to the build script,
not to `tspconfig.yaml`. Root `pnpm build`, `pnpm lint`, and `pnpm test:ci` include
this library.

New `test/**/*.test.ts` files are automatically included in the package tests,
root test workspace, and publishing pipeline.

Format TypeSpec sources with:

```bash
pnpm exec tsp format "libs/foundry-core/**/*.tsp"
```

## Samples

`samples/*.tsp` are small, standalone TypeSpec files that each import the
library (via a relative `../lib/main.tsp` import) and exercise one area —
pagination, error handling, and the job lifecycle templates. They are not
service specs; they exist to demonstrate usage and to catch regressions.
`test/samples.test.ts` compiles every file under `samples/` with
`@typespec/compiler`'s `compile()` and `NodeHost`, and asserts there are no
error diagnostics. Add a new `samples/*.tsp` file whenever a new area of the
library needs a worked example — it's picked up automatically.

## Usage

Once published, install the package alongside compatible
`@typespec/compiler`, `@typespec/http`, `@azure-tools/typespec-azure-core`, and
`@azure-tools/typespec-client-generator-core` packages, then import it:

```typespec
import "@azure-tools/typespec-foundry-core";

using Microsoft.Foundry.Core;
```

Specs in this repository resolve the workspace package through the root
dependency after `pnpm install`.

## Adding a lint rule

1. Define the rule in `src/rules/<rule-name>.ts`, using `.ts` imports for local
   modules. Use `createFoundryHttpRule` from `src/rules/http-rule.ts` for rules
   that inspect HTTP operations; it supplies cached Foundry operation, route,
   and job analysis. Use `createRule` from `@typespec/compiler` for other rules.
   Report findings through `createReporter` from `src/rules/rule-helpers.ts`, so
   that the rule reports each declaration once.
2. Import and register it in the `rules` array in `src/linter.ts`, which also
   adds it to the `data-plane` ruleset.
3. Document it in [docs/linter.md](docs/linter.md); the rule's `url` links to
   the section named after the rule.
4. Add its tests under `test/` using the compiler's rule tester via `testRule`
   in `test/tester.ts`. Use ruleset tests for composition and suppression
   behavior, and run
   the build and test commands above.

Projects that extend the `data-plane` ruleset run a new rule as soon as it
merges, and TypeSpec Validation treats its findings as errors. Before you add a
rule, compile those projects with it and, in the same pull request, fix the
existing findings or suppress them with `#suppress` directives that give the
reason.

## Publishing

`pnpm pack` runs `prepack` to emit JavaScript and declarations into `dist/`.
TypeScript rewrites relative `.ts` imports to `.js` in the emitted JavaScript.
pnpm's `publishConfig` overrides switch the packed `main` and `exports` to
`dist/index.js`, while the TypeSpec entrypoint remains `lib/main.tsp`.

The archive includes TypeSpec files, JavaScript, declarations, README, and license,
not implementation `.ts` files or tests. This avoids Node's restriction on
executing TypeScript inside installed `node_modules`. Packing does not modify
the workspace manifest or its source exports. Use **pnpm pack**, not npm pack,
so the manifest overrides and catalog versions are applied.

See [Publishing TypeSpec libraries](../../eng/README.md#publishing-typespec-libraries)
for automatic development releases on `latest` and the manual Azure Pipelines
release workflow.
