# Using the ARM API Reviewer Agent

The **ARM API Reviewer** is an interactive custom agent for Visual Studio Code
and the GitHub Copilot app. It reviews Azure REST API specification pull
requests and local specifications under development for conformance to the
[Azure REST API Guidelines][api-guidelines], ARM Resource Provider Contract
([RPC][rpc-contract]) rules, and repository conventions. It validates OpenAPI
(Swagger), TypeSpec, and example files against 100+ codified rules derived from
the RPC, Azure REST API Guidelines, and patterns identified by analyzing review
comments from tens of thousands of PRs across both repos.

## Prerequisites

- **The public repository** ([Azure/azure-rest-api-specs][public-repo])
  cloned locally. The agent definition, instructions, skills, and prompts all
  live in this repository.
- Use one of these supported interactive hosts:
  - **Visual Studio Code** with [GitHub Copilot][copilot-ext] and
    [GitHub Copilot Chat][copilot-chat-ext] installed. Open the clone as the
    workspace.
  - **GitHub Copilot app** with the clone configured as a local project. Start
    an interactive project session for that project.
- **GitHub authentication** is required for PR reviews. The agent uses the
  GitHub MCP server, which authenticates through OAuth. If prompted, authorize
  the connection. Authentication also enables reviews in the private
  `azure-rest-api-specs-pr` repository. A local-only review does not require
  GitHub access.

For a PR review, the workspace can remain on `main` because the agent fetches
the PR files directly from GitHub. For a local review, use the branch and
working tree that contain the specification under development.

## How to Open the Agent

In Visual Studio Code:

1. Open the **Copilot Chat** panel (Ctrl+Shift+I or select the Copilot icon).
2. In the agent picker, select **ARM API Reviewer**.
3. Type your request in the chat input.

In the GitHub Copilot app:

1. Open the local `azure-rest-api-specs` project.
2. Start an interactive session and select **ARM API Reviewer** as the agent.
3. Type your request in the session input.

## Automated Review (GitHub Actions)

The ARM API Reviewer also runs automatically as a GitHub Actions workflow
(`.github/workflows/arm-api-review.md`) so that authors get feedback the
moment an eligible PR event occurs -- no human reviewer needs to invoke the
VS Code agent manually.

### When reviews run automatically

| Trigger                          | Condition                                                                                                                                                          |
| -------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Initial review handoff           | Summarize Checks establishes readiness and explicitly dispatches the first review for an eligible non-draft ARM PR                                               |
| `WaitForARMFeedback` label added | Applying the label triggers a review directly when added by a user with write access or above to a non-draft PR                                                  |
| `ARMChangesRequested` label removed | Removing the label requests a fresh review on a non-draft PR; requires write access or above, but does not require `WaitForARMFeedback`                       |
| `/arm-review` comment            | On-demand: posted by a user with write access or above; runs on drafts and without `WaitForARMFeedback`, unless `skip-arm-review` is present                       |
| `workflow_dispatch`              | On-demand: repository maintainer triggers manually with a PR number; skipped when `skip-arm-review` is present                                                     |

> **Re-review after fixes:** If `ARMHumanReviewRequired` is present, reply with
> evidence and use `/arm-review` for a fresh assessment without clearing the hold.
> Otherwise remove `ARMChangesRequested` to request a fresh AI review.
> The reviewer does not wait for Summarize Checks to restore
> `WaitForARMFeedback`; queue labels are reconciled independently.
> Label-triggered reviews require a non-draft PR. Label changes made using
> `GITHUB_TOKEN` do not trigger another workflow.
> The on-demand triggers (`/arm-review`,
> `workflow_dispatch`) do not require `WaitForARMFeedback` and can run on drafts,
> but all GitHub Actions triggers honor `skip-arm-review`.

**Fork PRs and permissions:** The workflow **supports PRs from forks**
(`forks: ["*"]`), matching the other PR workflows in this repo. gh-aw's
built-in role check only lets users with **write access or above** trigger it,
with one explicit exception for `github-actions[bot]`, which lets the trusted
Summarize Checks automation explicitly dispatch the initial review.
An externally-authored fork PR can also be reviewed when a maintainer adds
`WaitForARMFeedback`, removes `ARMChangesRequested`, or posts `/arm-review`;
later pushes alone do not request a fresh review. Fork PRs are handled safely
because the agent never checks out untrusted PR head code (`checkout: false`),
reads spec files only through the read-only GitHub MCP toolset (which
additionally runs at `approved` integrity for defense in depth), and writes only
through gh-aw `safe-outputs`.

### On-demand review with `/arm-review`

Post `/arm-review` as a comment on any PR to request a fresh review. This is
useful after pushing fixes to address earlier findings:

```text
/arm-review
```

**Who can use it:** repository collaborators with write access or higher
(enforced by gh-aw's built-in role check). Posting `/arm-review` without
sufficient permissions is silently ignored.

The command body must be exactly `/arm-review`. Eligible runs create one
updateable status comment on the PR with a link to the Actions run. This is the
authoritative progress signal for comment-triggered runs, which execute against
the default branch and may not appear in the PR Checks tab.

### Semantic review completion

The automated workflow publishes a completed `ARM Semantic Review` result only
after the final independent Critic verification succeeds. Finding or graph
failures, incomplete reconciliation, coverage expansion/discussion requests,
and missing or failed dispatches keep the result **Review incomplete** and
withhold auto-signoff. An earlier success cannot clear a later failure; a
successful retry within the three-dispatch budget can complete the review.

The publisher checks the declared final verdict against Copilot's structured
task dispatch, subagent identity, and response in GitHub-hosted agent job logs
for the same run attempt, PR, and pinned head SHA. A reviewer-authored field,
quoted marker, or model-writable artifact alone is not proof of verification.
The Critic's verdict body must agree with its marker. CLI recording must be a
single literal `safeoutputs record_arm_semantic_review` command matching the
recorded result; its successful completion must follow the final Critic response.
Both CLI and tool recordings must match all six fields, including the total and
NEW Blocking counts. Missing or conflicting evidence cannot set a human hold.
For harness retries, evidence is retained only across the same resumed session.
Unavailable logs also leave the result incomplete. This establishes runtime
provenance, not proof that the Critic's semantic judgment is correct; it trusts
GitHub Actions and the configured Copilot runtime, not a compromised runner.
The shared interactive protocol still treats coverage as advisory for posting;
automated semantic completion requires coverage approval.

### Labels

| Label                 | Effect                                                                                                                                                                   |
| --------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `skip-arm-review`     | Opts out of automated ARM API review for this PR                                                                                                                         |
| `ARMHumanReviewRequired` | Protected merge hold added by the trusted reviewer job for verified NEW Blocking findings. Only an authorized reviewer may clear it after recording a decision. |
| `ARMChangesRequested` | Reviewer requests changes. Vetoes auto-signoff; the unattended reviewer never clears it. |
| `WaitForARMFeedback`  | Routine review queue. Summarize Checks removes it on approval, requested changes or human escalation. |

See the [ARM on-call queue, transitions and resolution evidence](validation/arm-auto-signoff.md).
An automated approval is not routine review work. An escalation always needs a
human decision, even if sign-off is still visible or a rerun is clean.

### Opting out

Add the `skip-arm-review` label to a PR to permanently disable automated ARM
API review for that PR. The label can be removed later to re-enable it.

> **Note:** `skip-arm-review` prevents all GitHub Actions review triggers,
> including `/arm-review` and `workflow_dispatch`. It does not prevent a
> repository collaborator from running a manual review via VS Code.

### Large pull requests

Very large PRs are reviewed with a reduced scope rather than skipped. If a PR
changes more than **50** files or more than **5,000** lines under
`specification/`, the workflow defaults to a **scoped review**: it reviews the
highest-risk subset of the changed files (new API version directories first,
then `resource-manager` JSON and TypeSpec sources, then configuration files,
with example files dropped first) and states in the review summary how many
files were covered and what was left out. **No action is required from the
author**. The assigned Azure API reviewer covers the remaining files as part of
the standard review process.

### What the automated review covers

The GitHub Actions workflow applies the same rules as the VS Code agent:

- OpenAPI v2 (Swagger) JSON specifications under `specification/**`
- TypeSpec (`.tsp`) source files and `tspconfig.yaml`
- Example files under `specification/**/examples/`
- `readme.md` AutoRest configuration and suppressions

Files outside `specification/**` are skipped.

### Consistency across review contexts

The reviewer runs in two contexts: the unattended GitHub Actions workflow and
the interactive **ARM API Reviewer** in Visual Studio Code or the GitHub Copilot
app. Both contexts apply the same rule sources, overall output limit, severity
policy, and default finding set. PR reviews also share the same NEW Blocking
escalation criteria. Local reviews never post comments or change
labels.

Four consequences worth knowing as an author or reviewer:

- **Interactive PR reviews have a human approval gate.** The agent shows
  findings in chat and posts only after a reviewer approves. A local review
  stops after presenting its Critic-verified report because there is no PR
  posting surface.
- **Only the automated path pins a model.** The workflow and eval suite use the
  same reviewed model. The interactive agent uses the model selected by the
  user in Visual Studio Code or the GitHub Copilot app.
- **When independent verification is unavailable, severity is preserved, not
  softened.** If the review Critic cannot run, findings keep their original
  severity and the summary says so plainly. Because nothing verified them, that
  run does **not** apply `ARMHumanReviewRequired`; a human decides whether the
  finding should move the ARM review queue.
- **A clean review is not a human decision.** A clean or downgraded unattended
  review cannot clear an escalation or a reviewer's changes request. In an
  interactive review, the ARM reviewer can record the disposition explicitly.

The automated workflow is maintained in both repositories. Changes must be
mirrored so a pull request in either one receives the same automated review.
The shared rules above are what keep the outcomes consistent.

The automated review runs on a **pinned model**, so every automated run reviews
with the same model and its behavior changes only in a reviewed commit rather
than drifting from run to run. The ARM eval suite pins the same model, so eval
results reflect what production actually does.

Interactive reviews are **not** pinned to a model. They run on the model
selected in the interactive host, so wording and emphasis can vary from an
automated review. The shared rules keep the substance the same.

The current profile is supported by Visual Studio Code and local project
sessions in the GitHub Copilot app. It is not published in the GitHub.com
Copilot cloud agent picker because its prompt exceeds that host's
30,000-character limit. Browser/cloud support is tracked separately in
[issue 45843](https://github.com/Azure/azure-rest-api-specs/issues/45843).

### Bot identity and comment deduplication

The automated workflow posts review comments under a stable bot identity.
Every standalone finding, review summary, and consolidated top-level
clarification carries a machine-readable `posted-by: arm-api-reviewer-agent`
marker, so the
[Comment Reconciliation](#comment-reconciliation-on-repeat-reviews) logic
(Scenarios A–F plus conflict clarification) works end-to-end for all three entry
points. The marker is hidden in interactive VS Code comments and visible as
italic text in unattended workflow comments because the publisher strips HTML
comments. Reply-only reconciliation messages stay inside their existing thread
and do not need a finding marker. Repeat runs do not duplicate comments.

### Cross-session reconciliation

The same reconciliation rules apply regardless of how a review starts:

1. A human runs the ARM API Reviewer from Copilot Chat and approves posting.
2. The GitHub Actions workflow runs when the PR is ready for ARM review.
3. An authorized collaborator posts `/arm-review`.

Before posting, each session inventories inline review threads, top-level PR
conversation comments, and pull request review bodies. Feedback from humans and
all prior agent sessions participates in matching, including resolved,
outdated, and marker-free comments. Marker text alone never authorizes a
resolution. Autonomous ownership requires a valid marker and the trusted
`github-actions[bot]` author; prior feedback counts regardless.

Findings are matched by rule or topic, affected API element, and corrective
outcome rather than exact wording or line number. When an actionable comment
already covers a finding, no duplicate finding is posted. When the new session
would contradict existing guidance, it replies in the existing inline thread
or posts one consolidated top-level clarification. That clarification states
the prior position, current evidence, current guidance, and why the conclusion
changed. Human-authored threads are never resolved automatically.

### Approval-label awareness

Every review records the exact API-review approval labels observed on the PR
next to the reviewed commit. The recognized labels are
`BreakingChange-Approved-*`, `Versioning-Approved-*`,
`Approved-Suppression`, and `Approved-TypeSpecSuppression`; the review states
`none` when no matching label is present.

Breaking-change and suppression findings are still posted when a matching
PR-level label exists because the label may cover only some changes. Each such
comment names the matching label and asks the author to confirm that the
approval covers that specific finding. If it does, the only remaining action
for that comment is to resolve the conversation. Otherwise, the author must
obtain the appropriate approval or address the finding.

## Reviewing a PR Interactively

In the agent chat, type your request directly:

Provide a PR number, URL, or shorthand:

```text
Review PR #12345
```

```text
Review https://github.com/Azure/azure-rest-api-specs/pull/12345
```

For the private repo, use the full URL or shorthand:

```text
Review specs-pr#12345
```

**How the agent resolves PR references:**

| Input                      | Resolved repository                                                                                                                                                                                                                                                               |
| -------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Bare number (e.g. `12345`) | Defaults to `Azure/azure-rest-api-specs`. If not found, asks whether the PR is in the private repo.                                                                                                                                                                               |
| `specs#<number>`           | `Azure/azure-rest-api-specs`                                                                                                                                                                                                                                                      |
| `specs-pr#<number>`        | `Azure/azure-rest-api-specs-pr`                                                                                                                                                                                                                                                   |
| Full URL                   | Extracted from the URL. Must be `Azure/azure-rest-api-specs`, `Azure/azure-rest-api-specs-pr`, or a fork of either. URLs pointing to other repositories are declined.                                                                                                             |
| Fork URL                   | Treated as a recognized fork if the repo's `parent.full_name` (resolvable via `gh repo view <owner>/<repo> --json parent` or the PR payload's `head.repo.parent.full_name`) equals `Azure/azure-rest-api-specs` or `Azure/azure-rest-api-specs-pr`. Otherwise the agent declines. |

If the PR is not found in the resolved repository, the agent will ask you to
clarify or confirm before trying the other repo. If the PR is not found in
either repository, the agent reports the error and stops.

## Reviewing a Local Specification

The interactive agent can review a file or directory from the local
`azure-rest-api-specs` working tree before a PR exists. Provide an absolute path
or a path relative to the active workspace or Copilot app project:

```text
Review C:\repos\azure-rest-api-specs\specification\contoso\resource-manager\Microsoft.Contoso\preview\2026-03-01-preview
```

For a local review, the agent:

1. Confirms that the target is inside the active `azure-rest-api-specs` or
   `azure-rest-api-specs-pr` repository.
2. Creates a read-only content snapshot of the supported files under the
   requested path. Uncommitted files are included.
3. Runs the full applicable OpenAPI, ARM, TypeSpec, example, suppression, graph,
   and downstream-CI checks.
4. Locates the nearest applicable previous API version and performs the same
   breaking-change and `[NEW]`/`[EXISTING]` analysis used for PR reviews.
5. Invokes the ARM API Review Critic to independently re-read the same local
   snapshot before presenting findings.

Local review is read-only. The agent does not modify files, post PR comments, or
change labels. If a reviewed file changes while the review is running, the
snapshot is invalidated and the agent asks to restart so findings cannot be
reported against mixed file versions.

The local repository must be the active workspace or project. If the path is
outside it, open that clone in Visual Studio Code or add it as a GitHub Copilot
app project, then start the review there.

## Agent Topology

The ARM API review workflow uses two agents, but **users only ever invoke
the `ARM API Reviewer`.** The second agent (`ARM API Review Critic`) is an
internal subagent invoked automatically by the Reviewer at Step 7 as a
safety gate before findings are presented for posting. On the happy path the
Critic is invisible in chat; it becomes visible only when it materially
changed a finding (downgrade, reclassification, drop) or could not run.

| Agent                 | Who invokes it                         | Why it exists                                                                                                                                                                                                                                                                                                                                                                                               |
| --------------------- | -------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ARM API Reviewer      | You                                    | Optimized for **recall**: find every spec violation that should be flagged.                                                                                                                                                                                                                                                                                                                                 |
| ARM API Review Critic | The Reviewer (automatically at Step 7) | Optimized for **precision**: independently re-fetch files, re-quote rule text verbatim, and re-classify `[NEW]`/`[EXISTING]` for every finding before it is posted. A separate agent with a narrower tool surface (read-only) is what makes the verification non-rubber-stamp. When the Critic cannot be reached, the run says so and the findings are reported as unverified rather than silently skipped. |

In Visual Studio Code and the GitHub Copilot app, users invoke only the
Reviewer. The Critic is an internal subagent and is not intended for direct
invocation.

In GitHub Actions, gh-aw exposes the Critic through the workflow's inline
`arm-api-review-critic-runtime` subagent. That runtime loads the canonical
Critic agent and Reviewer-to-Critic protocol from `.github/agents/` before
verifying findings. Importing the protocol into the Reviewer prompt alone does
not make the Critic callable.

For a PR review, the agent will:

1. Fetch the PR metadata and changed files from GitHub.
2. **Choose a review track** based on the changed files (see [Review Tracks](#review-tracks) below).
3. Load the applicable rule sets (OpenAPI, ARM, TypeSpec).
4. Compare against the previous API version to detect breaking changes (full-review track only).
5. **Run a downstream-CI impact check** on any finding whose proposed fix
   would add or tighten a type, format, decorator, `x-ms-*` extension, or
   schema constraint. If the fix would trigger a required LintDiff rule
   (for example, `R3017 GuidUsage` on ARM control-plane GUIDs), the
   finding is phrased as a multi-option recommendation -- not a directive --
   and carries a `downstream-rule:` field in its telemetry marker. The
   conflict-aware rule catalog lives in
   [`linter-rule-coverage.md`](../.github/skills/azure-api-review/references/linter-rule-coverage.md).
6. **Run an independent critic pass** that re-verifies every finding's rule citation, line number, and
   classification before anything is shown to you. This happens silently on the happy path; you only see
   critic activity when a finding was downgraded, reclassified, dropped, or the critic could not run.
7. Produce a structured report with every violation tagged as **[NEW]** (introduced in this PR) or **[EXISTING]** (pre-existing).

### When the session is invalidated mid-review

If the PR head commit SHA changes after the agent pinned the session
(typically because the PR author pushed new commits while the review
was in flight), the critic returns `Finding accuracy = INVALIDATED`.
The report drafted against the prior SHA is unsafe to post -- the file
content the agent judged no longer matches the PR -- so the agent
emits a `SESSION INVALIDATED` message instead and asks you to choose:

- **(a) Restart** -- re-run the review against the new head SHA,
  pinning a fresh session.
- **(b) Abandon** -- stop without posting anything.

The agent does not silently re-pin and continue; auditable SHAs are
the whole point of pinning the session.

### When structural (Step 3.5) graph derivation fails

On the full-review track the agent builds resource, operation, and
data-flow graphs as a structural pass that catches findings nothing
else in the review surfaces (orphan resources, asymmetric CRUD,
secret-in-LIST, `$ref` cycles, silent breaking changes via reference
removal). If graph derivation fails -- typically a context-budget
overrun on a very large spec or a `$ref` resolver error -- the agent
follows a three-step fallback:

1. **Retry with smaller scope** (per-namespace partitioning, then
   merge). This is the default and resolves most failures silently.
2. **Continue with a visible failure banner.** If retry fails, the
   agent renders a `[!CAUTION]` block at the top of the report stating
   "Step 3.5 graph derivation failed; structural findings unavailable"
   plus a one-line cause, and proceeds with the remaining steps. The
   review is **not** mistaken for complete -- the banner makes the
   gap explicit so you can decide whether to merge as-is, ask for a
   human structural spot-check, or hold the PR. The Critic input uses
   `Graphs: false; graph-mode: derivation-failed`. Fast-path reviews use
   `graph-mode: fast-path`, and size-based rendering downgrades use
   `graph-mode: size-downgrade`, so the Critic never has to infer the mode from
   banner presence.
3. **Abort** only if you explicitly direct the agent to stop, usually
   when the PR touches secret-bearing properties or LIST operations
   where Step 3.5 is the primary detection mechanism.

The agent never silently continues a full-review PR without
structural analysis -- the banner is the contract.

## Review Tracks

The agent classifies each PR into one of two tracks to avoid spending full-review effort on trivial changes:

| Track           | When it applies                                                                                                                                                                                                                                | What's skipped                                                                       |
| --------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------ |
| **Fast path**   | The PR modifies _only_ example files, description-only edits inside specs, or non-AutoRest sections of `readme.md`, AND is under 200 lines total.                                                                                              | Breaking-change comparison and cross-file consistency checks. The critic still runs. |
| **Full review** | Any change to a `.json` spec under `stable/` or `preview/`, any `.tsp` source change, any new API version directory, any `readme.md` AutoRest tag/input-file change, any `suppressions.yaml` change, or any PR with 200 or more lines changed. | Nothing. Every step runs.                                                            |

When the agent is uncertain whether a PR qualifies for the fast path, it defaults to the full review.

## Understanding the Report

The report is organized by severity and origin:

| Section                        | Meaning                                                                                                  |
| ------------------------------ | -------------------------------------------------------------------------------------------------------- |
| **Blocking Issues - New**      | Violations introduced in this PR. Must be fixed before merge.                                            |
| **Blocking Issues - Existing** | Pre-existing violations carried forward from previous versions. Should be fixed but are not regressions. |
| **Warnings - New**             | Non-blocking issues introduced in this PR. Should be fixed.                                              |
| **Warnings - Existing**        | Pre-existing non-blocking issues. Consider fixing.                                                       |
| **Suggestions**                | Optional improvements.                                                                                   |
| **Breaking Change Analysis**   | Summary of breaking changes vs. the previous API version.                                                |

Each finding includes:

- **Rule ID** -- e.g., `RPC-Put-V1-01`, `ARG001`, `TSP-REQUIRED-V1`
- **File path and line number** -- exact location (e.g., `line 42` or `line 10-15`)
- **JSON path** (for OpenAPI) -- e.g., `$.paths['/widgets'].put.responses.200`
- **Issue description** -- what is wrong
- **Fix suggestion** -- exact code/JSON change to apply

## Posting Comments on a PR

After reviewing the report, you can ask the agent to post findings as PR review comments:

```text
Post the approved review comments on PR #12345
```

The agent will always present findings in chat first and wait for your
explicit approval before posting anything to the PR.

## Comment Tracking Markers

Standalone findings and summaries carry the per-finding marker below.
Consolidated top-level conflict clarifications use the reconciliation marker
shown afterward. Reply-only reconciliation messages remain inside an existing
thread and do not need a marker.

The marker's fields and their order are the same everywhere, but the delimiter
depends on where the comment came from. An interactive VS Code review posts it
as the hidden HTML comment shown here. The automated workflow posts the same
fields as a single italic plain-text line instead, because its publisher strips
HTML comments before they reach GitHub. Either form is a valid marker.

<!-- markdownlint-disable MD013 -->

```html
<!-- posted-by: arm-api-reviewer-agent | rule: <RULE-ID> | category: <category-slug> | severity: blocking|warning|suggestion | classification: new|existing | critic: pass|warn|override|unknown | head-sha: <sha> [| downstream-rule: <LINTER-RULE-ID>] [| override-reason: <required-when-critic=override>] -->
```

<!-- markdownlint-enable MD013 -->

**Fields:**

- `rule` -- the rule ID of the finding (e.g., `RPC-Put-V1-11`, `SEC-SECRET-DETECT`).
- `category` -- the finding's issue type, from a closed vocabulary of eleven
  values such as `schema-and-property-design`, `security-and-secrets`, or
  `long-running-operations`. This is what makes findings countable by category
  without re-reading rule IDs, and it decides the finding's drop group when the
  overall 20-comment limit is exceeded. The canonical list and drop-group
  mapping are in
  [Finding categories](https://github.com/Azure/azure-rest-api-specs/blob/main/.github/agents/protocols/arm-api-review-critic.protocol.md#finding-categories).
  Use `summary` for comments that don't flag a single rule.
- `severity` -- one of `blocking`, `warning`, or `suggestion`.
- `classification` -- `new` (introduced in this PR) or `existing` (pre-existing technical debt).
- `critic` -- the Critic's per-finding verdict (`pass`, `warn`, `override`, or
  `unknown`). `override` means a Critic `FAIL` was overridden by a human
  reviewer. `unknown` means the Critic was unavailable and no independent
  per-finding verdict exists.
- `head-sha` -- the Reviewer-pinned session SHA used for the review. When the
  Critic runs, it independently re-fetches against this same SHA; when
  `critic: unknown`, the value still anchors the Reviewer session.
- `downstream-rule` -- present when the finding's suggested fix interacts
  with a conflict-aware required CI rule (for example, `R3017 GuidUsage`).
- `override-reason` -- required only when `critic: override`;
  must be a non-empty, specific justification of at least 20 characters and
  include either an instruction-file line anchor or a verbatim counter-quote
  from the cited rule.

Consolidated top-level conflict clarifications end with:

<!-- markdownlint-disable MD013 -->

```html
<!-- posted-by: arm-api-reviewer-agent | reconciliation: clarification | critic: pass|warn|unknown | head-sha: <full-40-char-session-sha> -->
```

The unattended workflow uses the same fields as visible italic text:

```text
_posted-by: arm-api-reviewer-agent | reconciliation: clarification | critic: pass|warn|unknown | head-sha: <full-40-char-session-sha>_
```

<!-- markdownlint-enable MD013 -->

The interactive VS Code marker is invisible in the rendered PR view but is
present in the raw comment body returned by the GitHub API. The unattended
workflow marker is visible italic text because its publisher strips HTML
comments. Both forms serve two purposes:

1. **Reconciliation attribution** -- on repeat reviews, the marker helps
   attribute prior comments, but it is not authentication. Trusted ownership
   for autonomous resolution additionally requires author
   `github-actions[bot]`. A substring match on
   `posted-by: arm-api-reviewer-agent` remains useful for backward-compatible
   attribution and queries, never as the sole authority to mutate a thread.

2. **Telemetry and querying** -- the marker enables querying all
   agent-posted comments across PRs via the GitHub API. This is useful for
   gathering metrics on review volume, rule violation frequency, and
   resolution rates.

### Example queries

**List agent comments on a single PR:**

```bash
gh api repos/Azure/azure-rest-api-specs/pulls/{pr}/comments --paginate \
  --jq '.[] | select(.body | contains("posted-by: arm-api-reviewer-agent"))
    | {id, created_at, path, line}'
```

**Count agent comments on a PR:**

```bash
gh api repos/Azure/azure-rest-api-specs/pulls/{pr}/comments --paginate \
  --jq '[.[] | select(.body | contains("posted-by: arm-api-reviewer-agent"))] | length'
```

**Find open escalations for human review:**

```bash
gh search prs --repo Azure/azure-rest-api-specs --state open --label ARMHumanReviewRequired \
  --json number,title --limit 50
```

Then iterate over the returned PR numbers with the per-PR query above.

## Comment Reconciliation on Repeat Reviews

When the agent reviews a PR that already has comments or review bodies (from a
prior run of the agent, another ARM reviewer, or automated checks), it
reconciles its findings before posting anything. This prevents duplicate or
contradictory noise and keeps the PR discussion useful.

The agent builds a paginated inventory of inline review threads, top-level PR
conversation comments, and pull request review bodies. It includes resolved,
outdated, and collapsed threads and handles each finding according to these
scenarios:

- **A -- Already covered:** the same semantic finding (rule or topic, affected
  API element, and corrective outcome) is already actionable on any discussion
  surface, and no matching inline anchor shifted. The finding is skipped and no
  new comment is posted. Exact wording, line number, author, or marker presence
  does not make it new. A line shift selects scenario B or C instead.
- **B -- Line shifted (trusted workflow-owned):** same rule, code moved, and
  the old comment has a valid marker authored by `github-actions[bot]`. The
  stale thread is resolved and replaced at the current line.
- **C -- Line shifted (other origin):** same rule and moved code, but trusted
  workflow ownership is not proven. The thread stays open and receives only a
  line-shift reply.
- **D -- No standalone new findings:** all findings are SKIP-COVERED,
  REPLY-LINE-SHIFT, or CLARIFY-CONFLICT. No duplicate standalone finding is
  posted. The agent lists each matching existing item with its clickable URL
  and executes only the planned replies, consolidated clarifications, or
  fix-verified resolutions.
- **E -- Trusted workflow-owned violation fixed:** an unresolved comment with a
  valid marker authored by `github-actions[bot]` flags a violation that is now
  fixed. The agent plans to thank the author and resolve the thread.
  **Important:** approval of
  the overall plan is **bulk consent** that auto-resolves every Scenario E
  thread without a separate per-thread prompt. The plan-approval prompt makes
  this scope explicit by stating:
  - the **count** of Scenario E rows (auto-resolved) and Scenario F rows
    (per-thread approval),
  - the **URLs** of the trusted workflow-owned threads that will be auto-resolved (first 15
    inline, rest in the plan table),
  - the **alternative**: choose **Execute selectively** to keep specific
    Scenario E rows unresolved, or **Cancel** to leave every existing
    thread untouched,
  - the **rollback cost**: a thread auto-resolved in error can be reopened
    manually on github.com. Later sessions treat the resolved thread as prior
    coverage and do not duplicate it elsewhere, so reopen that thread to
    restore its unresolved state.
- **F -- Other-origin violation fixed:** an unresolved thread without trusted
  workflow ownership flags a violation that is no longer present. The
  interactive agent surfaces it for explicit per-thread consent; the automated
  workflow leaves it untouched.
- **Conflict clarification:** when the new session would give materially
  incompatible guidance for the same semantic finding, it does not post a
  competing finding. It replies in the existing inline thread or posts one
  consolidated top-level clarification linking the conflicting top-level
  comments/review bodies. The clarification states the prior position, current
  evidence, current guidance, and why the conclusion changed.

Before executing any actions, the agent presents a **reconciliation summary**:

```text
Reconciliation plan:
- Post 3 new comments (2 blocking, 1 warning)
- Resolve & re-post 1 comment (line shifted from L42 to L58) [Scenario B]
- Reply to 1 existing comment from a prior human reviewer (line shifted to L120) [Scenario C]
- Skip 4 findings -- already covered by existing threads [Scenario A]
- Propose resolving 2 comments -- violations addressed in latest changes [Scenario E]

Approve this plan?
```

You confirm the plan before any comments are posted, resolved, or replied to.

## Updating PR Labels

After posting review comments, the agent can also propose label changes on the PR:

- For a full, complete review, escalate only still-applicable, Critic-verified
  **NEW Blocking** findings with `ARMHumanReviewRequired`. Check severity and
  classification on the same finding, not the summary. Leave sign-off to its owner.
- An ARM reviewer who confirms that changes are required can add
  `ARMChangesRequested`. Summarize Checks reconciles `WaitForARMFeedback`.
- Warning, Suggestion, Existing Blocking, clarification-only and unverified
  findings do not trigger escalation. Existing Blocking findings still prevent
  the semantic check from passing, without overriding manual approval. A human must
  [record the resolution](validation/arm-auto-signoff.md#record-a-human-decision)
  before removing an existing hold.

The agent will propose these changes and wait for your explicit approval
before modifying any labels.

## Suppression Continuity Analysis

When a PR adds or modifies a `readme.md` containing `directive` / `suppress`
entries, or modifies a service-scoped `suppressions.yaml`, the agent performs
a **suppression continuity analysis** by comparing the new version's
suppressions against the base-branch version (the previous API version's
`readme.md`, or the prior `suppressions.yaml` on the base branch):

| Scenario                                                                 | What the agent does                                                                                                                                                                                                                                |
| ------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Carried-over suppression** -- same rule ID exists in both versions     | Acceptable. No action needed.                                                                                                                                                                                                                      |
| **Dropped suppression** -- exists in previous version but missing in new | Investigates whether the PR's spec changes fix the underlying violation. If yes, notes it as a positive finding. If not, flags a **warning** that the author may have accidentally dropped a required suppression (which would cause CI failures). |
| **New suppression** -- exists in new version but not previous            | Checks for a clear, specific `reason`. Flags suppressions with missing/vague reasons, security-related rule suppressions (`secret-prop`, `security-definition-missing`), or suppressions that mask issues the spec should fix.                     |
| **First version** -- no previous `readme.md` or `suppressions.yaml`      | All suppressions are treated as new and validated per the rules above.                                                                                                                                                                             |

For `suppressions.yaml`, the inventory key is the `tool` + `path` + `rule` (or
`code`) tuple rather than the rule ID alone, since the same rule can be
suppressed independently for different paths.

This analysis helps catch accidentally dropped suppressions that would break CI,
as well as unjustified new suppressions that mask real compliance issues.

## What Gets Reviewed

| File pattern                                  | Rules applied                                                                 |
| --------------------------------------------- | ----------------------------------------------------------------------------- |
| `specification/**/resource-manager/**/*.json` | Generic OpenAPI + ARM-specific rules                                          |
| `specification/**/data-plane/**/*.json`       | Generic OpenAPI + data-plane checks                                           |
| `specification/**/*.tsp`                      | TypeSpec rules                                                                |
| `specification/**/tspconfig.yaml`             | TypeSpec config rules                                                         |
| `specification/**/examples/*.json`            | Validated against the spec they reference                                     |
| `specification/**/*.json`                     | Any other OpenAPI JSON -- generic rules                                       |
| `specification/**/readme.md`                  | AutoRest config -- tag configurations, input file lists, and **suppressions** |
| `specification/**/suppressions.yaml`          | Service-scoped suppression entries; continuity analysis vs. the base branch   |

### Key Rule Areas

- **Versioning** -- `YYYY-MM-DD[-preview]` format, no breaking changes, uniform versioning within a service
- **Naming** -- camelCase properties, PascalCase models, `{Resource}_{Verb}` operationIds
- **ARM resources** -- tracked resource CRUD completeness, PATCH constraints, secret handling, ARG compatibility
- **TypeSpec** -- project structure, decorators, doc comments, ARM resource patterns, `union` vs `enum`
- **Security** -- no secrets in GET responses, `x-ms-secret` annotations, proper auth definitions
- **LRO** -- correct `x-ms-long-running-operation` usage, response schemas, polling headers
- **Suppressions** -- `readme.md` and `suppressions.yaml` continuity across API versions
  (carried-over, dropped, and new suppressions)

## Reporting a Reviewer Concern

Use `/arm-api-reviewer-issue` to describe a concern about the ARM API Reviewer
in ordinary language. The skill covers reviewer behavior, API-guidance
interpretation, review process, and supporting repository workflows.

1. Describe what you saw and what you expected. Share a public example if you
   have one. You do not need a rule ID or detailed process knowledge.
2. The skill researches relevant guidance and checks existing
   [ARM API Reviewer issues](https://github.com/Azure/azure-rest-api-specs/issues?q=is%3Aissue+state%3Aopen+label%3A%22ARM+API+Reviewer+agent%22).
   An exact duplicate returns the existing link without creating or changing
   an issue.
3. Review the complete proposed issue in the main chat, then use the separate
   approval prompt. The preview includes the title, body, destination, labels,
   and assignee, not just a file link or a copy hidden in the approval dialog.
   The skill files only in public `Azure/azure-rest-api-specs`; do not provide
   private evidence.
   When it says **"Awaiting your approval. No issue has been created."**, the
   draft is ready and needs your decision. Approve it, request edits, or cancel;
   there is no need to wait for more preparation or use a special approval phrase.
4. GitHub applies labels and assignees to a new issue only when the author has
   push access to the repository. Without it, the preview says that a maintainer
   needs to add the `ARM API Reviewer agent` label; the `ARM API Reviewer agent:`
   title prefix keeps the issue discoverable.
5. With push access, when Copilot is assignable and the draft is
   implementation-ready, the skill proposes assigning Copilot. Assignment starts
   Copilot cloud agent work toward a pull request that still needs human review.
   Copilot sees the issue title, description, and existing comments at assignment
   time, not comments added later. Put follow-up information on the pull request,
   as described in [GitHub's assignment guidance](https://docs.github.com/en/copilot/how-tos/copilot-on-github/use-copilot-agents/kick-off-a-task).
   Remove the assignee before approving if you do not want that.
6. After publication, the skill verifies the issue and returns its URL. Labels
   or comments added by repository automation, such as Issue Triage, are reported
   but are not treated as a mismatch. A missing approval, blocked check, or
   uncertain result is not reported as successful creation.

Example requests:

1. "The ARM reviewer did not start for my PR. Help me report it."
2. "The reviewer flagged a pattern that I believe our guidance allows."
3. "I would like clearer instructions for retrying a failed ARM review."

See the [issue-submission skill](../.github/skills/arm-api-reviewer-issue/SKILL.md)
for the scope, public-safety rules, and approval workflow.

## Tips

- **Be specific.** Include the PR number or URL in your request. This produces
  faster, higher-quality PR results. For a local review, include the exact file
  or directory path.
- **Breaking change reviews.** Ask the agent to compare two specific
  versions: `"Compare the 2024-03-01 and 2024-07-01 versions of this
spec for breaking changes"`.
- **Re-review after updates.** After the PR author addresses feedback,
  re-run the review to confirm all issues are resolved. The agent's
  comment reconciliation will handle de-duplication automatically.

## Scope and Limitations

The agent **does**:

- Review OpenAPI v2 (Swagger) JSON specifications
- Review TypeSpec (`.tsp`) source files and `tspconfig.yaml`
- Review `readme.md` suppressions and perform suppression continuity analysis across API versions
- Detect breaking changes between API versions
- Review local files and uncommitted changes in the active workspace or project
- Post review comments on PRs (with your approval)
- Propose escalation or requested changes with your approval

The agent **does not**:

- Modify specification files -- its review of API specs is read-only
- Read arbitrary local paths outside the active workspace or Copilot app project
- Generate SDKs
- Author new TypeSpec projects from scratch
- Fix CI pipeline failures -- see the [CI Fix Guide](ci-fix.md)
- Review SDK code, pipeline configs, or infrastructure files

## Related Resources

### External Guidelines

- [Azure REST API Guidelines](https://github.com/microsoft/api-guidelines/blob/vNext/azure/Guidelines.md)
- [Azure Resource Provider Contract (RPC)](https://eng.ms/docs/products/arm/api_contracts/resource-provider-contract/v10)
- [Getting Started with OpenAPI Specifications](Getting%20started%20with%20OpenAPI%20specifications.md)
- [Getting Started with TypeSpec Specifications](Getting-started-with-TypeSpec-specifications.md)
- [Azure Breaking Changes Policy](https://aka.ms/AzBreakingChangesPolicy)
- [CI Fix Guide](ci-fix.md)
- [Directory Structure](https://aka.ms/azsdk/spec-dirs)

### Agent Files (under `.github/`)

| File                                            | Purpose                                                                                                                                                        |
| ----------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `agents/arm-api-reviewer.agent.md`              | Agent definition -- persona, workflow, PR resolution, comment reconciliation                                                                                   |
| `instructions/arm-api-review.instructions.md`   | ARM control-plane review rules covering RPC, policy, template deployment, what-if/preflight, secrets, property design, and more                                |
| `instructions/openapi-review.instructions.md`   | Generic OpenAPI review rules                                                                                                                                   |
| `instructions/typespec-review.instructions.md`  | TypeSpec review rules                                                                                                                                          |
| `instructions/typespec-project.instructions.md` | TypeSpec project structure rules (referenced by the TypeSpec review file)                                                                                      |
| `skills/azure-api-review/SKILL.md`              | Shared review skill manifest and maintenance guidance                                                                                                          |
| `skills/azure-api-review/references/*.md`       | Shared references covering cross-cutting, ARM control-plane, and data-plane review areas. The ARM reviewer loads only the references applicable to its review. |
| `copilot-review-instructions.md`                | Instructions for Copilot Code Review (automated inline PR comments -- separate from the agent)                                                                 |
| `.github/workflows/arm-api-review.md`           | GitHub Actions workflow source -- automated trigger on PR open and on-demand via `/arm-review`                                                                 |

### Evaluation Suite

The agent is validated by an automated evaluation suite covering ARM resource structure, property design,
operations, breaking changes, suppressions (both `readme.md` and
`suppressions.yaml`), example files, TypeSpec review, fast-path triage,
report format, and more. The tests run against fixture files with seeded
violations and verify the agent detects each issue.

To run the eval suite after making changes to the agent, instruction files,
skills, **or the automated workflow configuration** (`.github/workflows/arm-api-review.md`):

```powershell
cd .github/skills/evals/arm-api-reviewer
.\run-evals.ps1
```

The script automatically clones and builds the

<!-- cspell:words vally -->

[vally](https://github.com/microsoft/vally) framework, runs all
tests, and prints a pass/fail summary. Pass `-VallyRepo` to point to an
existing clone, `-Suite` to run a single category, or `-SkipBuild` to skip
rebuilding. Run `Get-Help .\run-evals.ps1 -Detailed` for all options.

Include the eval results in any PR that modifies the agent, its rules, or the
automated workflow configuration so reviewers can assess the impact.

See [`.github/skills/evals/arm-api-reviewer/README.md`](../.github/skills/evals/arm-api-reviewer/README.md)
for full documentation on test categories, fixtures, graders, and adding
new tests.

### Rule Maintenance

The instruction files are derived from the authoritative upstream documents
(RPC contract, Azure REST API Guidelines, TypeSpec Azure docs). Each file
includes an `Upstream alignment` date in an HTML comment at the top,
indicating when the rules were last verified against the upstream sources.

Rules that overlap with existing linter checks are annotated with
`(Also enforced by: ...)` so the agent avoids duplicating findings that
CI linters already caught. See the "Maintenance & Upstream Alignment"
section in `SKILL.md` for the full maintenance process.

> [!NOTE]
> The original [`cloud-and-ai-microsoft/resource-provider-contract` GitHub
> repository][rpc-contract-archive] was archived by its owner on July 28, 2026
> and is read-only.
> Maintained RPC documentation is now published in the ARM engineering docs.
> The archived repository remains a historical snapshot and may require
> Microsoft GitHub Enterprise access; reviewer rules are encoded locally so the
> agent does not depend on fetching either source at review time.

<!-- Link references -->

[api-guidelines]: https://github.com/microsoft/api-guidelines/blob/vNext/azure/Guidelines.md
[rpc-contract]: https://eng.ms/docs/products/arm/api_contracts/resource-provider-contract/v10
[rpc-contract-archive]: https://github.com/cloud-and-ai-microsoft/resource-provider-contract
[public-repo]: https://github.com/Azure/azure-rest-api-specs
[copilot-ext]: https://marketplace.visualstudio.com/items?itemName=GitHub.copilot
[copilot-chat-ext]: https://marketplace.visualstudio.com/items?itemName=GitHub.copilot-chat
