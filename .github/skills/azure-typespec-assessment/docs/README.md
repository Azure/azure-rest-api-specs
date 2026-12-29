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

Full mode is the default. To request a faster assessment, ask for **fast mode**
or add `--assessment-mode fast` to the coordinator command. Fast retains REST
and downstream SDK compatibility, compiler-derived Documentation Completeness,
internal semantic analysis, inference, and source association. It skips all
Azure Guidelines work and evidence. Its report shows only the three assessed
dimensions with direct TypeSpec source links and an explicit omission notice.
Guidelines are **not assessed**, never passed. Use `--assessment-mode full`
for the complete Guidelines workflow.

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

`preparation-manifest.json` and `workflow-state.json` record cache hits/misses,
rebuild diagnostics, reused logical bytes/files, and dependency/import/compiler
timings separately. Reused byte counts describe linked files, not physical
disk-space savings from pnpm hardlinks. Logs stay in the assessment output.

[Browse reports for 13 existing PRs](https://wonderful-coast-0b5cc5a00.3.azurestaticapps.net)
or read the [high-level design spec](https://github.com/Azure/azure-sdk-tools/blob/main/tools/azsdk-cli/docs/specs/typespec-assessment.spec.md)
and [detailed design](design.md).
