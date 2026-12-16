# Azure TypeSpec Assessment

Use `azure-typespec-assessment` with your coding agent to review TypeSpec
changes and generate an assessment report without modifying your source.
Make sure the skill is available to your agent.

## 1. Assess local code

Open your TypeSpec repository and ask:

```text
Use azure-typespec-assessment to assess the current TypeSpec changes in the Microsoft.ServiceNetworking/ServiceNetworking specification.
```

Replace the specification name with the one you are working on. Local assessment
is the primary experience; you do not need to open a PR first.

If you omit the baseline, the agent asks you to confirm `origin/main` or provide
another ref or commit ID before starting. You can specify a commit ID directly
to skip the question:

```text
Use azure-typespec-assessment to assess the current TypeSpec changes in the Microsoft.ServiceNetworking/ServiceNetworking specification against commit <commit-id>.
```

## 2. Assess a PR

Provide the PR URL:

```text
Use azure-typespec-assessment to assess the TypeSpec changes for PR https://github.com/Azure/azure-rest-api-specs/pull/44988.
```

The skill does not require a separate PR checkout or manual project lookup. PR
assessment requires authenticated `gh` and `git` commands. The skill identifies
the changed TypeSpec scope, compares the relevant API versions, and produces a
validated report.

## Results

The agent starts a local-only report server after rendering and returns a
clickable `http://127.0.0.1:<port>/assessment.html` link. Keep the assessment
session running while viewing the report. Structured results remain available
at the absolute `assessment.json` path returned by the agent.

## Dependency cache

The coordinator installs dependencies with pnpm automatically, including for
historical revisions with `package-lock.json`. Historical lockfiles are imported
without changing source; conversion that selects dependency versions outside the
original lockfile fails explicitly. Compiler/emitter versions must still match
the selected revision. Original tarball integrity checks are retained even when
a registry mirror advertises a different checksum algorithm.

Compatible base/target workspaces and subsequent runs share a prepared
environment outside the report directory. The default cache is
`%LOCALAPPDATA%\azure-typespec-assessment` on Windows,
`~/Library/Caches/azure-typespec-assessment` on macOS, and
`${XDG_CACHE_HOME:-~/.cache}/azure-typespec-assessment` on Linux.
Set `AZSDK_ASSESSMENT_CACHE_DIR` or pass `--cache-dir <directory>` to the
coordinator to choose another location. Use a local disk, not a shared network
filesystem. Stop assessments before manually removing their cache; existing
report workspaces contain links to it.

The first hit for an environment in each coordinator process runs a frozen,
offline pnpm verification after a fast package-layout check. This restores a
missing transitive package from the shared store without network access.
Matching baseline and target environments reuse the same verified result, so
the verification does not run twice in one assessment.

`preparation-manifest.json` and `workflow-state.json` record cache hits/misses,
rebuild diagnostics, reused logical bytes/files, and dependency/import/compiler
timings separately, including offline verification time. Reused byte counts describe linked files, not physical
disk-space savings from pnpm hardlinks. Logs stay in the assessment output.

[Browse reports for 13 existing PRs](https://wonderful-coast-0b5cc5a00.3.azurestaticapps.net)
or read the [high-level design spec](https://github.com/Azure/azure-sdk-tools/blob/main/tools/azsdk-cli/docs/specs/typespec-assessment.spec.md)
and [detailed design](design.md).
