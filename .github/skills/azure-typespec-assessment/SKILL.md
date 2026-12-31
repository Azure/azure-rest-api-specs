---
name: azure-typespec-assessment
description: 'Assess Azure TypeSpec Git diffs for semantic intent, REST and downstream SDK breaking changes, Azure Guidelines compliance, and documentation completeness. Generate a read-only assessment without modifying the TypeSpec source. WHEN: "assess TypeSpec changes", "review TypeSpec diff", "check TypeSpec breaking changes", "assess TypeSpec against Azure Guidelines", "explain TypeSpec REST impact", "review TypeSpec documentation". DO NOT USE FOR: editing, fixing, or otherwise modifying TypeSpec; use azure-typespec-author for authoring and remediation.'
license: MIT
metadata:
  author: Microsoft
  version: "0.0.0-beta"
---

# Azure TypeSpec Assessment

Assess only the user-selected TypeSpec scope, normally before a PR exists. Never modify the user's assessed source, branch, index, or working tree; isolated temporary sparse worktrees and artifacts belong under the chosen work directory. Prepared dependency environments may also be reused from the coordinator-managed OS user cache.

## Before starting a local assessment

Check whether the user explicitly supplied or confirmed the baseline for this
assessment. If not, your first assessment action must be to ask:
**"Compare against origin/main, or a different branch or commit?"**
Use the host's user-question tool when available and wait for the answer.
Do not start preflight, compute a merge base, create work artifacts, or run
analysis before confirmation. Permission to assess the code is not permission
to choose its baseline; merely announcing `origin/main` is not confirmation.
Use a supplied baseline without asking again. Existing-report replay does not
need this question; for PR assessment, use the PR's actual target baseline.

For every fresh assessment, the coordinator is the first operational command.
For a PR, run `run-assessment-analysis.ts --pr <url-or-number> --repo <repo>
--output <work>` immediately. For local code, run it immediately with
`--base`, `--specification`, `--repo`, and `--output` once the baseline is
known. Do not run separate Git status/diff/fetch/worktree, PR metadata,
dependency, or project-discovery commands first. Diagnose only a concrete
blocker returned by the coordinator.

Follow the [complete workflow](references/workflow.md). Apply the [classification rules](references/classification.md), including the detailed [downstream cases](references/downstream-breaking-cases.md), check [documentation completeness](references/document-quality.md), and produce exactly the [required outputs](references/output-contract.md). In full mode only, perform the [Azure Guidelines search](references/agentic-search.md) against the [official document catalog](references/reference-document-links.md).

## Assessment modes

The coordinator accepts `--assessment-mode full|fast`; omitted mode means `full`,
including for historical artifacts without a mode. Use fast only when explicitly
requested, including by accepting the authoring skill's fast-assessment offer.
Both modes retain the complete source comparison, internal semantic
analysis, inference, post-judgment source association, runtime provenance, REST
compatibility, downstream SDK compatibility, and compiler-derived Documentation
Completeness.

Fast skips all Azure Guidelines requests, catalog reads, ranking, retrieval, and
judgment. Do not read Guidelines-only references or create
`compliance-search-evidence.json`. Keep `catalogScores`, `fetchedDocuments`,
`failedRetrievals`, `searchBlockers`, and `complianceJudgments` empty; supplied
Guidelines work is rejected. Compliance is `not-assessed` with
`skippedReason: fast-mode` and exact unassessed-intent coverage, never a pass.
The fast report presents only REST, downstream SDK, and Documentation Completeness,
with direct source links and explicit omissions; Semantic analysis remains internal.

## Required completion

After guarded finalization succeeds, the assessment is not complete until the
rendered report is served and linked:

1. Start `scripts/serve-assessment.ts --file <work-directory>/assessment.html`
   through the host's attached background or long-lived process mechanism.
2. Immediately read startup output from the running process through the host's
   process-output reader. Do not wait for process completion or a completion
   notification: the server is intentionally long-lived.
3. Capture the printed `http://127.0.0.1:<port>/assessment.html` URL and confirm
   the process remains running.
4. Return that URL as the clickable **Assessment report** link and include the
   absolute `assessment.json` path for structured results.

Do not substitute a `file:` URL or only return filesystem paths.

## Boundaries

- Assessment is opt-in: run only when the user explicitly requests an assessment or review, or accepts the post-authoring offer from `azure-typespec-author`. Acceptance selects fast for that offer, not an implicit baseline. Do not run automatically during or after authoring, repeat a declined offer, or replace an explicit full assessment request with fast.
- In both modes assess the complete comparison: merge-base through `HEAD`, staged, unstaged, and relevant untracked changes.
- Derive semantic intents from changed TypeSpec source. Use AutoRest only to map those intents to REST operations and assess REST compatibility; use TCGC only for downstream SDK analysis.
- Check deterministic hunk coverage in `model-input.json`. Resolve only its declared `artifactReferences` and `evidenceSetId` entries when full evidence is needed. Skip inference when all hunks have candidates or explicit deterministic classifications. For `unknown` hunks only, write and validate `inference.json` before final judgment.
- When the coordinator returns `awaiting-agent-judgment`, continue immediately in the same task. Do not stop for a progress summary or require the user to say "continue." Read `agent-workspace/agent-index.json` once, then read its single bounded `model-input.json` exactly once. Read the compact decision schema listed in the index exactly once, resolving it relative to this skill directory; do not search for schemas. Do not recursively list the work directory, scan canonical artifacts broadly, or reread schemas during normal execution.
- If the input-reading tool saves oversized output to an explicitly reported temporary buffer, consume that exact buffer in bounded ranges as continuation of the same input read. This necessary transport read is not a second canonical-input read or permission to scan temporary directories. Do not reread the canonical model input simply to avoid the output limit.
- `api-version-publication` and `api-version-wide-change` intents are deterministic informational items. A version-wide change is identified from a `Versions` declaration with no directly owned operation and only version-transition/governance operation mappings; it does not use an operation-count threshold. Their affected operations remain in the final Semantic intents report, but they and their exclusively associated candidates are excluded from model input, inference, Azure Guidelines decisions, breaking-change relationships, and findings.
- In the unified AI stage (`pipelineVersion: 2`), execute two sequential steps in the **same** AI agent context without spawning a second AI subagent:
  - **Step 2a (Judgment; Guidelines in full mode only):** Summarize each assessed Semantic intent once and judge every deterministic and inferred REST/downstream candidate in `agent-workspace/agent-decisions.json` (schemaVersion 2, without `sourceReviews`). In full mode, rank the catalog once across all assessed Semantic intents, fetch four official documents once with ranked fallback, record provenance and extracted guidance once, and assess each included intent against that shared document set using only prefilled intent-scoped qualified `declarationNames`. Run the indexed `materialization.command` (`materialize-assessment-results.ts --work <work-directory>`) to validate and freeze `assessment-judgment.json` (`judgmentHash` + `sourceIndexHash`). Do not invent URLs, operations, symbols, sources, or guidance.
  - **Step 2b (Post-Judgment Source Association in the same AI turn):** Inspect the JSON returned by `materialization.command`. When `sourceAssociationRequired` is `false` (`itemCount: 0`, zero confirmed REST/downstream breakings), `materialize-assessment-results.ts` automatically writes a `not-applicable` `source-association.json` and transitions to `ready-for-finalization` — proceed directly to finalization. When `sourceAssociationRequired` is `true`, stay in the same AI turn: read `agent-workspace/source-association-input.json` once (and `sourceAssociationDecisions` schema if needed), review only the deduplicated confirmed REST/downstream items with `keep` (`rationale` optional), `refine`, `associate`, or `unresolved`, use `materialization.querySourceCommand` (`materialize-assessment-results.ts --work <work-directory> --query-source --item <id> --name <name>` or repeatable `--query <id>=<name>`) only when additional scoped declarations are needed (never scan `source/source-index.json` or `.tsp` files broadly), write `agent-workspace/source-association-decisions.json`, and run `materialization.sourceAssociationCommand` (`materialize-assessment-results.ts --work <work-directory> --source-association`). Never revise frozen verdicts, severities, grouping, or candidate coverage in Step 2b. Historical single-phase (`schemaVersion: 1`) inputs retain their original source-review contract.
- In full mode, treat a completed search with no governing guidance as `no-applicable-guidance`; count it as assessed and do not create a blocker. Fast mode is always explicitly `not-assessed`.
- Check documentation deterministically from compiler results only for newly added operation, model, enum, and interface declarations. A declaration is complete when the compiler returns a nonempty effective document, including inherited documentation. Missing or empty documentation creates a finding with the exact TypeSpec declaration. Never compare documentation text with code or send documentation to the Agent.
- Report Azure Guidelines and Documentation Completeness independently with explicit coverage. Documentation with no eligible newly added declarations is `not-applicable`; unavailable compiler evidence remains `not-assessed`.
- Overall safety covers REST and downstream SDK impact only.
- If an existing project's selected previous API version is explicitly absent from head, do not compare historical base@oldVersion with head@target or infer compatibility. Preserve the unavailable baseline metadata and reuse target-only Semantic analysis with the real source diff. Continue Azure Guidelines (full mode only) and compiler-driven Documentation Completeness when their own evidence is ready. Missing before artifacts do not prove historical absence or an added operation. Discovery and compiler failures do not activate this path; available projects retain their comparisons.
- Once `workflow-state.json` reaches `ready-for-finalization` (immediately after Step 2a when zero breakings are confirmed, or after Step 2b `--source-association` succeeds), run one guarded invocation of `finalize-assessment.ts --work <work-directory>`. Do not separately assemble, validate, and render. Finalization requires validated `assessment.json` and `assessment.html`; user-facing completion additionally requires the served report link described above. A stale or missing source artifact cannot bypass frozen-input validation.
- Retain blockers as **Potential limits** in the report appendix and stop after assessment. Do not author fixes or remediate TypeSpec.
