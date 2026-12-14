# SDK Breaking Change Detection, Analysis, and Mitigation Workflow

## Overview

SDK breaking changes must be detected and addressed before a specification pull request can
merge. This process identifies breaking changes early and prevents them from propagating to
downstream SDK repositories, reducing back-and-forth across repositories and stages.

To support this process, we will implement GitHub Actions workflows that automatically detect SDK
breaking changes in specification pull requests and propose mitigations for contributors to review
and apply.

### Architecture

There are two workflows:

- `SDK Breaking Change Analysis`
- `SDK Breaking Change Mitigation`

**Flow**:

```mermaid
flowchart TD
  L([SDK Breaking Change Labels succeeds])

  subgraph A["SDK Breaking Change Analysis"]
    AG["Resolve analysis trigger<br/>1. Validate the trigger and eligibility<br/>2. Publish analysis status"]
    AC["Analyze SDK breaking changes<br/>1. Check out specifications and analyze affected SDK projects<br/>2. Upload analysis results"]
    AP["Publish results job<br/>1. Download this run's analysis results<br/>2. Validate result freshness and post a PR comment<br/>3. Upload PR identity artifacts"]
    AG -->|"eligible"| AC
    AC -->|"job succeeds or fails"| AP
  end

  L --> AG
  AG -->|"not eligible"| AD([Analysis workflow completes])
  AP --> AD

  subgraph M["SDK Breaking Change Mitigation"]
    MG["Resolve mitigation trigger<br/>Read analysis artifacts, validate freshness, and publish mitigation status"]
    MC["Mitigate successful project analyses<br/>Capture diff and upload mitigation result"]
    MP["Publish results job<br/>1. Download this run's mitigation results<br/>2. Validate result freshness and post a PR comment<br/>3. Upload PR identity artifacts"]
    MG -->|"eligible"| MC
    MC -->|"job succeeds"| MP
  end

  AD -->|"successful run"| MG
  MG -->|"not eligible"| MD([Mitigation workflow completes])
  MP --> MD
```

## Developer implementation contract

This section documents the workflow permissions and responsibilities, trust boundaries, artifact
ownership and schema compatibility, and freshness and status invariants. It also describes the
analysis and mitigation workflows, including their triggers, execution, concurrency controls,
result schemas, and PR comment behavior.

### Workflow permissions and contracts

| Workflow                                              | Permissions                                                                                                                                                                                                                           | Contract                                                                                                                                         |
| ----------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
| [Analysis](../../sdk-breaking-change-analysis.yaml)   | `resolve`: `actions: read`, `contents: read`, `pull-requests: read`. `analyze`: `contents: read`, `copilot-requests: write`. `publish-results`: `actions: read`, `contents: read`, `issues: write`, `pull-requests: write`.           | Resolve one PR/language, analyze affected projects, upload results, and publish the analysis comment in a separate job within the same run.      |
| [Mitigation](../../sdk-breaking-change-mitigate.yaml) | `resolve-trigger`: `actions: read`, `contents: read`. `mitigate`: `contents: read`, `copilot-requests: write`, `pull-requests: read`. `publish-results`: `actions: read`, `contents: write`, `issues: write`, `pull-requests: write`. | Classify resolution strategies, propose mitigation edits, and publish results and selected suppression-only commits from a separate trusted job. |

### Trust boundaries and workflow-chain constraints

- Keep workflow orchestration and publishing modules in the trusted workflow checkout. Check out
  specification PR content separately under `repositories/azure-rest-api-specs`; do not import
  publisher code from that checkout.
- Generation and mitigation consume PR specifications and run language tooling. Their execution
  jobs have `contents: read` and `copilot-requests: write`, but no issue or PR write permissions.
  A read-only repository token does not make the input specifications trusted.
- Only the publisher jobs receive `issues: write` and `pull-requests: write`. The mitigation publisher
  also receives `contents: write` to commit selected suppression files. They consume JSON and
  status data, not executable code from result artifacts. Never execute or apply the downloaded
  `customizationCode` diff in a publisher.
- Within each workflow, `publish-results` downloads artifacts from the current run; omit `run-id`.
  The mitigation resolver and execution job consume analysis artifacts from the exact upstream run
  identified by `github.event.workflow_run.id`. Do not use a latest-run lookup. Schema validity
  alone does not establish artifact provenance.
- Preserve the exact upstream workflow names in `workflow_run.workflows`. Mitigation starts only
  after `SDK Breaking Change Analysis` concludes successfully, including its publishing job.
- The analysis `publish-results` job depends on `analyze` and runs after success or failure,
  but not when `analyze` was canceled or skipped. A failure-only step creates a failure result
  before upload if analysis did not produce a result file.
- The mitigation `publish-results` job depends on `mitigate` and runs after success or failure.
  Canceled or skipped mitigation jobs skip publishing. Neither publisher
  separately reads eligibility artifacts.

### Artifact ownership and compatibility

[types.ts](./types.ts) owns the versioned `AnalysisResultSchema` and `MitigationResultSchema`;
both currently require `schemaVersion: 1`. Producers and consumers must agree on filenames,
field names, language identities, and status meanings. An incompatible change requires coordinated
schema-version and consumer updates; changing an artifact's display name alone does not version it.

| Artifact                                     | Producer                                                 | Consumer                                                                  | File and invariant                                                                                                                                          |
| -------------------------------------------- | -------------------------------------------------------- | ------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `sdk-breaking-change-analysis-status`        | Analysis workflow: `resolve` job                         | Mitigation resolver                                                       | `run`: unversioned plain-text `true` or `false` plus newline. Mitigation proceeds only for `true`. This is analysis eligibility, not completion or success. |
| `sdk-breaking-change-analysis-results`       | Analysis workflow: `analyze` job                         | Same-run analysis publisher and upstream-artifact consumers in mitigation | `sdk-breaking-change-analysis.json`: `AnalysisResultSchema`, version 1.                                                                                     |
| `sdk-breaking-change-mitigate`               | Mitigation workflow: `resolve-trigger` job               | Diagnostic artifact; execution is gated by resolver outputs               | `run`: unversioned plain-text `true` or `false` plus newline. Indicates mitigation eligibility, not whether every change was resolved.                      |
| `sdk-breaking-change-mitigation-results`     | Mitigation workflow: `mitigate` job                      | Mitigation publisher                                                      | `sdk-breaking-change-mitigation.json`: `MitigationResultSchema`, version 1.                                                                                 |
| `issue-number=<number>` and `head-sha=<sha>` | Analysis and mitigation workflows: `publish-results` job | Downstream PR status workflows                                            | Values are encoded in artifact names, not JSON; preserve those prefixes.                                                                                    |

### Freshness and status invariants

1. Keep `prNumber`, `headSha`, and `sdkLanguage` associated throughout analysis, mitigation,
   artifacts, outputs, and comments. Use the analyzed specification SHA, not the workflow
   checkout's default-branch SHA.
2. Both analysis trigger paths reject fork PRs. Automatic label-triggered runs additionally
   compare the label artifact's SHA with the live PR head before analysis.
3. The mitigation resolver requires that analysis was requested, that the overall analysis succeeded,
   and that the current PR head matches the analyzed SHA before setting mitigation eligibility to `true`. Mitigation
   preserves the input analysis SHA in its output and processes only projects with
   `analysisStatus: "success"`. Empty breaking-change lists do not invoke customization.
4. Both publishers compare successful results with the current PR head immediately before
   producing their reports. A mismatch produces a stale-result warning instead of an outdated
   change table.
   Failure results are reported without that freshness check.
5. Overall `status: "success"` means execution completed, not that no breaking changes remain.
   Read per-project `analysisStatus` for analysis and per-change `isResolved` for mitigation.
   Individual project failures can coexist with an overall successful analysis.
6. The eligibility artifact is written by the resolver even when analysis will not run. A `true`
   eligibility file does not guarantee that a result file was produced: setup or analysis can fail
   first. Analysis creates a failure-result JSON before upload when its result file is missing.

### `SDK Breaking Change Analysis` workflow

The [analysis workflow](../../sdk-breaking-change-analysis.yaml) detects and analyzes SDK breaking
changes and produces an artifact and a GitHub Actions job summary.

#### Triggers and execution

- `workflow_dispatch`: accepts `pr_number` and `sdk_language`. Language inputs use repository-map
  keys such as `Go`, `Python`, `Java`, `Js`, and `Net`.
- `workflow_run`: runs after `SDK Breaking Change Labels` completes successfully. The resolver
  reads its PR number, head SHA, and language-specific breaking-change label artifacts. Analysis
  runs only when the supported label artifact has the value `true`.
- Both paths reject fork PRs. For an automatic run, the current PR head must also match the SHA
  recorded by the label workflow.

The resolver exposes the PR number, head repository and SHA, SDK language and repository, and
`should-run` as job outputs. When eligible, the analysis job:

1. Identifies affected TypeSpec projects from the files changed in the PR.
2. For each project, runs SDK generation, build, and breaking-change detection. Python skips the build step.
3. Writes the result JSON and a job summary containing generation, build, and detection details.
4. upload the result artifact.

After `analyze` job completed, the same workflow's `publish-results` job publishes the PR comment.

#### Concurrency control

The `analyze` job uses the concurrency group `sdk-breaking-analysis-<pr-number>-<sdk-language>`
with `cancel-in-progress: true`. A new analysis job cancels any in-progress analysis job for the
same PR and SDK language, whether triggered manually or by the labels workflow. Jobs for different
PRs or SDK languages use separate groups and can run concurrently. This control applies to the
analysis job, not the resolver, the same-run publishing job, or the downstream mitigation workflow.

#### Output artifacts and schema

Both artifacts have a seven-day retention period:

| Artifact                               | File                                | Purpose                                                                                                                        |
| -------------------------------------- | ----------------------------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| `sdk-breaking-change-analysis-status`  | `run`                               | Plain-text `true` or `false`, followed by a newline. Indicates whether analysis was eligible to run, not whether it succeeded. |
| `sdk-breaking-change-analysis-results` | `sdk-breaking-change-analysis.json` | Versioned analysis result consumed by the same-run publisher and the downstream mitigation workflow.                           |

The result contract is defined by [AnalysisResultSchema](./types.ts). The publisher validates the
downloaded JSON against this schema before using it.

```typescript
type AnalysisResult = {
  schemaVersion: 1;
  prNumber: number;
  headSha: string;
  sdkLanguage: string;
  analysisWorkflowUrl: string;
  status: "success" | "failure";
  errorMessage?: string;
  projects: {
    typespecProject: string;
    sdkPackage: string;
    analysisStatus: "success" | "failure" | "skipped";
    breakingChanges: {
      breakingChange: string;
      category: string;
      suggestedFix: string;
    }[];
  }[];
};
```

Example of a successful result containing a detected breaking change:

```json
{
  "schemaVersion": 1,
  "prNumber": 42,
  "headSha": "00850ca596599f280dc140fa4cc14dc613e9192b",
  "sdkLanguage": "Go",
  "analysisWorkflowUrl": "https://github.com/Azure/azure-rest-api-specs/actions/runs/123",
  "status": "success",
  "projects": [
    {
      "typespecProject": "specification/service/Widget.Service",
      "sdkPackage": "armwidget",
      "analysisStatus": "success",
      "breakingChanges": [
        {
          "breakingChange": "Model property removed",
          "category": "spec change",
          "suggestedFix": "Restore the removed property."
        }
      ]
    }
  ]
}
```

#### Publish result in PR comment

The `publish-results` job uses
`always() && (needs.analyze.result == 'success' || needs.analyze.result == 'failure')` to download
results from the same run after analysis succeeds or fails. It skips publication when analysis
was canceled or skipped. Before uploading, a failure-only step preserves any existing result file
or creates a valid `status: "failure"` result with the resolved PR number, head SHA, SDK language,
and workflow URL if setup or execution prevented analysis from writing one. The publisher reports
that failure instead of failing to download a missing artifact.

For a successful result, the publisher compares the PR's current head SHA with `headSha` before
posting the report. The comment starts with a language-specific command, followed by the analyzed
commit and one table per project:

```markdown
/azsdk sdk-breaking-analysis Go

## SDK Breaking changes for Go

**Analyzed commit:** `00850ca596599f280dc140fa4cc14dc613e9192b`

**Typespec Project:** specification/service/Widget.Service

**SDK Package:** armwidget

| #   | Breaking change        | Category    | Suggested fix                 |
| --- | ---------------------- | ----------- | ----------------------------- |
| 1   | Model property removed | spec change | Restore the removed property. |

[SDK breaking change analysis details](https://github.com/Azure/azure-rest-api-specs/actions/runs/123#breaking-changes)

<!-- sdk-breaking-change-head-sha: 00850ca596599f280dc140fa4cc14dc613e9192b -->
<!-- /azsdk sdk-breaking-analysis Go -->
```

Comment behavior:

- **Current successful result:** posts the report shown above.
- **Failed result:** posts an error message prefixed with a cross mark, the optional `errorMessage`,
  and a workflow-run link instead of the project tables. This path does not perform a freshness check.
- **Stale successful result:** posts a warning containing both the analyzed SHA and the current PR head
  SHA instead of publishing the old report.
- **Repeat publication:** updates the last matching comment authored by `github-actions[bot]`
  for the same language command. An identical body is left unchanged. Contributor-authored comments
  are not updated.

The publisher also exposes `issue_number` and `head_sha` outputs and uploads matching artifacts
for downstream PR status processing.

### `SDK Breaking Change Mitigation` workflow

The [SDK Breaking Change Mitigation workflow](../../sdk-breaking-change-mitigate.yaml) consumes
results from `SDK Breaking Change Analysis` and proposes mitigations for the detected
SDK breaking changes.

#### Triggers and execution

- `workflow_run`: listens for completion of `SDK Breaking Change Analysis`. The
  `resolve-trigger` job runs only when that analysis workflow concludes successfully.
- [resolveMitigationTrigger](./resolve-mitigation-inputs.ts) downloads the eligibility and result
  artifacts from the triggering analysis run. Mitigation proceeds only if the analysis `run` flag
  is `true`, the overall analysis status is `"success"`, and the current PR head SHA matches the
  analyzed `headSha`.
- If analysis was not requested, the analysis result indicates failure, or the SHA is stale, the
  resolver records mitigation eligibility as `false`. Missing artifacts and invalid results cause
  resolution to fail.

The resolver exposes the PR number, head repository and SHA, SDK language and repository, and
`should-run` as job outputs.
When eligible, the mitigation job:

1. Identifies successfully analyzed TypeSpec projects from the analysis results.
2. Analyzes each finding's resolution strategy using the PR diff and Copilot CLI with tools denied.
   Mitigation is the default. Suppression requires evidence of an intentional accepted break that
   cannot reasonably be mitigated in specification inputs; preview status alone is insufficient.
   Failed, incomplete, or invalid strategy analysis falls back to mitigation for all findings.
3. Runs customization only for findings selected for mitigation.
4. Writes the result JSON, strategy decisions with rationales, and a job summary.
5. Uploads the result artifact.

After `mitigation` job completed, the same workflow's `publish-results` job publishes the PR comment.

After successful mitigation execution, the trusted publisher merges selected findings into each
project's `sdk-suppressions.yaml` and commits only those files to the PR branch. It derives paths,
package names, and suppression entries from the original upstream analysis, not AI-generated edits.
Existing suppressions are retained and duplicate entries do not create a commit. Closed, forked,
or stale PRs are not modified; a concurrent branch update rejects the non-force push.
Mitigation customizations remain proposals and are not auto-committed.

Automatic suppression commits do not constitute SDK-owner approval or revalidation. Review the
commit linked in the publisher job summary and obtain the usual suppression approval. Commits made
with `GITHUB_TOKEN` do not trigger other GitHub Actions workflows; validation may require a new
contributor push or an explicit workflow dispatch for the new head SHA.

#### Concurrency control

The `mitigate` job uses the concurrency group `sdk-breaking-mitigate-<analysis-workflow-run-id>`,
with `cancel-in-progress: true`. It is scoped to the triggering analysis run, not to a PR/language
pair, and does not cover the resolver or same-run publishing job.

#### Output artifacts and schema

The mitigation workflow consumes `sdk-breaking-change-analysis-status` and
`sdk-breaking-change-analysis-results` from the triggering analysis run. It publishes two artifacts, each
retained for seven days:

| Artifact                                 | File                                  | Purpose                                                                                                                                                                     |
| ---------------------------------------- | ------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `sdk-breaking-change-mitigate`           | `run`                                 | Diagnostic mitigation eligibility flag: plain-text `true` or `false` plus newline. The `mitigate` job is gated by resolver outputs, not by the publisher reading this file. |
| `sdk-breaking-change-mitigation-results` | `sdk-breaking-change-mitigation.json` | Mitigation results and the captured specification diff consumed by the mitigation publisher.                                                                                |

The mitigation results artifact also contains `sdk-breaking-change-strategies.json`, using the
analysis schema with per-finding `resolutionStrategy` (`suppression` or `mitigation`) and
`resolutionReason`. Suppression selections remain `isResolved: false` in mitigation results because
they do not restore compatibility and still require review.

The analysis schema is described above. The mitigation module validates its output against
[MitigationResultSchema](./types.ts), and the publisher validates the downloaded result again.
The mitigation result contract is:

```typescript
type MitigationResult = {
  schemaVersion: 1;
  prNumber: number;
  headSha: string;
  sdkLanguage: string;
  mitigationWorkflowUrl: string;
  status: "success" | "failure";
  customizationCode: string;
  projects: {
    typespecProject: string;
    sdkPackage: string;
    breakingChanges: {
      breakingChange: string;
      suggestedFix: string;
      isResolved: boolean;
      typespecChangesSummary?: string[];
    }[];
  }[];
  errorMessage?: string;
};
```

For example, execution can succeed even if the CLI cannot resolve a change and produces no edits:

```json
{
  "schemaVersion": 1,
  "prNumber": 42,
  "headSha": "00850ca596599f280dc140fa4cc14dc613e9192b",
  "sdkLanguage": "Go",
  "mitigationWorkflowUrl": "https://github.com/Azure/azure-rest-api-specs/actions/runs/456",
  "status": "success",
  "customizationCode": "",
  "projects": [
    {
      "typespecProject": "specification/service/Widget.Service",
      "sdkPackage": "armwidget",
      "breakingChanges": [
        {
          "breakingChange": "Model property removed",
          "suggestedFix": "Restore the removed property.",
          "isResolved": false
        }
      ]
    }
  ]
}
```

An error caught by the outer mitigation handler, such as an invalid customization target, produces
`status: "failure"`, an `errorMessage`, and an empty `projects` array. Input-file or schema errors
occur before that handler and can prevent the mitigation result from being written. A failure-only
step before upload preserves any existing result or creates a valid failure result with the resolved
PR number, head SHA, SDK language, workflow URL, and empty customization code and projects.
The upload step runs with `if: always()`.

#### Publish result in PR comment

The `publish-results` job runs after `mitigate` succeeds or fails and downloads the mitigation result artifact
from the same workflow run. It does not read the mitigation eligibility artifact or run after a
canceled or skipped mitigation job. A JSON result with `status: "failure"` is published as a failure report.
For successful results, it compares the current PR head SHA with `headSha` before rendering the report.

The example above produces the following comment:

```markdown
/azsdk sdk-breaking-mitigate Go

## SDK breaking-change mitigation for Go

**Mitigation upon commit:** `00850ca596599f280dc140fa4cc14dc613e9192b`

**TypeSpec project:** specification/service/Widget.Service

**SDK package:** armwidget

**Breaking Changes:**

<details open><summary>View breaking changes</summary>

| Resolved | ID                                                                                                 | Breaking change        | Resolution                    | TypeSpec changes |
| -------- | -------------------------------------------------------------------------------------------------- | ---------------------- | ----------------------------- | ---------------- |
| ❌       | [example-change](https://github.com/Azure/azure-rest-api-specs/actions/runs/456 "How to suppress") | Model property removed | Restore the removed property. |                  |

</details>

**Customization Code:**

No mitigation changes were produced.
[View customization code in the workflow summary](https://github.com/Azure/azure-rest-api-specs/actions/runs/456)

<!-- sdk-breaking-change-head-sha: 00850ca596599f280dc140fa4cc14dc613e9192b -->
<!-- /azsdk sdk-breaking-mitigate Go -->
```

Comment behavior:

- **Current successful result:** displays one table per project with `Resolved`, `ID`,
  `Breaking change`, `Resolution`, and `TypeSpec changes` columns. The first column shows ✔️ for
  resolved changes and ❌ for unresolved changes; show `typespecChangesSummary`.
  Each change ID links to the workflow summary with a `How to suppress` hover hint.
  Nonempty tables appear in a details block that is expanded by default.
  The report also includes **Customization Code** as a fenced diff in a collapsed-by-default
  details block when edits exist, or the
  no-changes message above otherwise.
- **Failed result:** posts an error message prefixed with a cross mark, optional failure details,
  and the mitigation workflow link instead of the change tables. This path does not check freshness.
- **Stale successful result:** posts a warning containing the analyzed SHA and current PR head SHA
  instead of the mitigation report.
- **Repeat publication:** updates the last matching `github-actions[bot]` comment for the same
  language-specific mitigation command. Contributor comments remain unchanged; identical content
  requires no update.

The command and hidden markers follow the shared comment protocol. The publisher also emits
`issue_number` and `head_sha` outputs and matching artifacts for downstream PR status processing.
