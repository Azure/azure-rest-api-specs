# `eng/tools/suppressions`

`@azure-tools/suppressions` is the tool that reads `suppressions.yaml` files and returns the
suppressions applicable to a given tool and path. Validation tools across the
`Azure/azure-rest-api-specs` repository use it to let spec authors suppress specific checks for
specific files or directories.

> **Not what you're looking for?** This tool is for suppressing **validation-tool checks** via
> `suppressions.yaml`. To suppress a **TypeSpec lint rule** (`#suppress` directives in `.tsp` files or
> `linter.disable` entries in `tspconfig.yaml`), see
> [`TypeSpec Suppressions` CI check](https://github.com/Azure/azure-rest-api-specs/blob/main/documentation/ci-fix.md#typespec-suppressions).

This document has two audiences:

- **[Usage](#usage)** — for _users_ of the suppressions API, how to author `suppressions.yaml`
  files and query suppressions from the CLI or as a library.
- **[Folder structure & contributing](#folder-structure--contributing)** — for _developers_ of the
  suppressions tool, how the folder is organized and how to make changes.

## Usage

### Authoring `suppressions.yaml`

A `suppressions.yaml` file is a YAML array of suppression entries. When a tool checks a file or
directory, `getSuppressions` walks up the directory tree from that path to the filesystem root,
reads every `suppressions.yaml` it finds, and returns the entries matching the tool name and path.
Suppressions are ordered by file (closest to the path first), then within each file (top first).

Each entry supports the following properties:

- `tool` (required) — name of the tool the suppression applies to (matched exactly).
- `paths` — array of glob patterns, relative to the `suppressions.yaml` file, that the path under
  analysis must match. Patterns use [minimatch](https://github.com/isaacs/minimatch) syntax.
- `path` — convenience for a single pattern; if present it is inserted at the start of `paths`. At
  least one of `path` or `paths` must be present.
- `reason` (required) — human-readable explanation for the suppression.
- `rules` — optional array of rule names the suppression applies to.
- `sub-rules` — optional array of sub-rule names the suppression applies to.
- `if` — optional string of CommonJS JavaScript, evaluated in a prepared context, that must return
  truthy for the suppression to apply.

Example `suppressions.yaml`:

```yaml
- tool: TypeSpecRequirement
  paths: ["data-plane/Foo/stable/2023-01-01/*.json"]
  reason: Legacy API version predates the TypeSpec requirement.

- tool: TypeSpecValidation
  reason: Specs added as folder structure v1, not yet converted to v2
  rules: [FolderStructure]
  paths: [Automation.Management]
```

Once a service contains TypeSpec-generated Swagger, `TypeSpecRequirement` suppressions cannot
permit new handwritten API versions. Normally, an API version is new if its directory does not
exist on `main`. Changes within existing API versions, including newly added Swagger files,
retain their previous behavior and applicable suppressions.

Folder migrations can retain version-specific suppressions for historical Swagger. A Git-detected
Swagger rename establishes a relocated API version when it keeps the version identifier within
the same specification area and API plane. This also permits moves between `preview` and `stable`
without changing the version identifier. Copies, version changes, and moves across specification
areas or API planes do not qualify.

Migration is detected across `preview` and `stable` under the directory immediately containing
those folders, independently of other services and API planes. The check looks for generated
Swagger in the current checkout.

Services without generated Swagger retain the existing requirement: new handwritten API versions
require a version-specific suppression. Suppressions for other tools are unaffected.

### Command line

Build the package (see [contributing](#folder-structure--contributing)), then query suppressions
with the `get-suppressions` CLI:

```
pnpm exec get-suppressions <tool-name> <path-to-file-or-directory>
```

It prints a JSON array of the suppressions (which may be empty) for the given tool that apply to the
given file or directory:

```
pnpm exec get-suppressions TypeSpecRequirement specification/foo/data-plane/Foo/stable/2023-01-01/Foo.json
[{"tool":"TypeSpecRequirement","paths":["data-plane/Foo/stable/2023-01-01/*.json"],"reason":"foo"}]
```

### Library

The package exposes `getSuppressions` and `getSuppressionsForTools` for programmatic use:

```ts
import { getSuppressions, Suppression } from "@azure-tools/suppressions";

const suppressions: Suppression[] = await getSuppressions(
  "TypeSpecRequirement",
  "specification/foo/data-plane/Foo/stable/2023-01-01/Foo.json",
);
```

`getSuppressions(tool, path)` resolves `path`, throws if it does not exist, walks up the directory
tree collecting `suppressions.yaml` files, and returns the matching `Suppression[]`.

Diagnostic consumers can opt into source locations without changing the default output:

```ts
const suppressions = await getSuppressions(
  "TypeSpecValidation",
  projectPath,
  {},
  {
    includeSource: true,
  },
);
// Each entry's optional source contains its absolute YAML path and one-based line/column.
```

Use `getSuppressionsForTools(tools, path)` when a check recognizes multiple tool names:

```ts
import { getSuppressionsForTools } from "@azure-tools/suppressions";

const suppressions = await getSuppressionsForTools(
  ["SwaggerLintDiff", "SwaggerAll"],
  "specification/foo/data-plane/Foo/stable/2023-01-01/Foo.json",
);
```

The function checks unique tool names in the order provided and returns all matching entries.
Callers remain responsible for interpreting rule-scoped suppressions.

To include source locations, pass `{ includeSource: true }` as the fourth argument to either
function. The third argument remains the context for conditional suppressions:

```ts
const suppressions = await getSuppressions(
  "TypeSpecValidation",
  "specification/foo/Microsoft.Foo",
  {},
  { includeSource: true },
);
// Each suppression has a source, e.g.
// { path: "/absolute/path/to/suppressions.yaml", line: 12, column: 3 }
```

`source.path` is absolute; `source.line` and `source.column` are one-based positions of the YAML
entry's value (usually the first key of a block mapping). Locations are absent by default,
including in CLI output.

A directory glob can suppress every Swagger file below an API-version folder:

```yaml
- tool: SwaggerLintDiff
  path: data-plane/Foo/stable/2023-01-01/**
  reason: Temporarily skip LintDiff for this API version.
```

Swagger wrappers recognize these tool names:

- `SwaggerLintDiff`
- `SwaggerModelValidation`
- `SwaggerSemanticValidation`
- `SwaggerBreakingChange`
- `SwaggerBreakingChangeCrossVersion`
- `SwaggerAll` for all of the wrappers above

## Folder structure & contributing

```
eng/tools/suppressions
├── cmd/      # Executable CLI entry point (exposed via package.json "bin")
├── src/      # The tool source (TypeScript)
├── test/     # Vitest unit + end-to-end tests and fixtures
├── package.json        # "bin", scripts, dependencies
├── tsconfig.json       # Type-checking / build config
└── vitest.config.ts    # Test + coverage config
```

### `src`

- [`src/suppressions.ts`](./src/suppressions.ts) — the core implementation: `getSuppressions`,
  `getSuppressionsForTools`, `getSuppressionsFromYaml`, the `Suppression` type, and the zod schema
  that validates `suppressions.yaml`.
- [`src/index.ts`](./src/index.ts) — the package entry point. Exports the suppression APIs and
  `Suppression`, and provides `main` for the CLI.

### `cmd`

CLI entry point exposed via `package.json` `"bin"`.
[`cmd/get-suppressions.js`](./cmd/get-suppressions.js) backs `pnpm exec get-suppressions` by running the
built `dist/src/index.js`.

### `test`

[Vitest](https://vitest.dev/) tests:

- [`test/suppressions.test.ts`](./test/suppressions.test.ts) — unit tests for
  `getSuppressionsFromYaml`.
- [`test/suppressions.e2e.test.ts`](./test/suppressions.e2e.test.ts) — end-to-end tests for
  `getSuppressions` against the fixtures under `test/e2e/`.
- `test/e2e/` — sample folder trees with `suppressions.yaml` files used by the e2e tests.

### Contributing

When changing the tool, keep the source, tests, and this document in sync. Build first (the CLI runs
from `dist/`), then add or update tests under `test/`.

Useful scripts (run from `eng/tools/suppressions`):

| Command                 | Description                                               |
| ----------------------- | --------------------------------------------------------- |
| `pnpm run build`        | Compile TypeScript to `dist/`.                            |
| `pnpm test`             | Run tests in watch mode (vitest).                         |
| `pnpm run test:ci`      | Run tests once with coverage.                             |
| `pnpm run lint`         | Run oxlint with the repository-root configuration.        |
| `pnpm run format`       | Format with the repository-root Oxfmt configuration.      |
| `pnpm run format:check` | Check formatting without writing.                         |
| `pnpm run check`        | Run build, lint, format check, and tests (the full gate). |
