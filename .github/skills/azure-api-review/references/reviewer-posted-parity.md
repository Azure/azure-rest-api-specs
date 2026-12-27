<!-- NOTE: This comment is for file maintainers only and is not rendered.
     Upstream alignment: 2026-08-15
     Source of truth for the Reviewer-Posted Parity contract referenced by
     `arm-api-review.instructions.md`, `openapi-review.instructions.md`, and
     `typespec-review.instructions.md`. Prior to consolidation the same
     hard-rules list was duplicated across all three instruction files; the
     duplicates drifted (marker form, severity glyphs). Edit here only. -->

# Reviewer-Posted Parity

**REQUIRED -- no divergence.**

Parity is expressed against the **agreed finding set** -- the reconciled and,
where a host enforces output limits, deterministically budgeted set of findings
the reviewer and critic have agreed to post individually. Candidates excluded
by a documented output budget are not entries in this set; the run must
disclose their count and themes without rendering them as canonical finding
bodies. Whatever is posted to the GitHub PR **MUST** be **byte-for-byte
identical** to the corresponding entries in that agreed finding set. There
**MUST** be no discrepancy in content, count, ordering, severity, rule IDs,
links, code blocks, examples, fix snippets, or the trailing per-comment
telemetry marker (the comment body's last line containing
`posted-by: arm-api-reviewer-agent` plus the required fields defined in
the [protocol per-comment marker schema](../../../agents/protocols/arm-api-review-critic.protocol.md#per-comment-telemetry-marker-step-6-canonical-body-and-step-8-posting)).

## Review modes

The agreed finding set is acted on differently depending on **review
mode**. Mode is determined by execution context, not inferred ad hoc:

- **Interactive mode** -- the reviewer/critic agents run in a
  human-facing session (e.g., Copilot chat / VS Code). The agreed
  finding set is **presented** to the human reviewer, who decides which
  findings to post. Parity applies to the **human-approved subset**:
  agreed set -> human-approved subset -> posted set. Only findings the
  human selects are posted; each posted comment is still byte-for-byte
  identical to its agreed-set entry.
- **Autonomous mode** -- the agents run headless in GitHub Actions
  (under the gh-aw workflow; an Actions context is present). There is
  **no human gate** and the review **MUST NOT** wait for human
  confirmation. The agreed finding set is acted on directly:
  net-new findings are **posted**, trusted workflow-owned findings whose
  violation is now addressed are **resolved**, and duplicates are **skipped**.
  Parity applies across both the posted set (net-new
  findings) and the resolved set (addressed findings). The one-to-one,
  verbatim-reproduction, and post-post verification rules below apply to
  whatever is posted.

**Default when unsure:** if an Actions/gh-aw context is present, treat
the run as autonomous; otherwise treat it as interactive.

## Single review-body summary

Every posted ARM review uses exactly one non-empty review body as its public
header and summary. That body contains the reviewed commit, Critic-verification
disclosure, scope disclosure when applicable, approval-label inventory, finding
counts, key themes, and summary telemetry marker. The specific findings follow
as review comments in the same review; findings that cannot be anchored to the
PR diff are included in a dedicated subsection of the review body.

Do not post a separate top-level summary comment, including for a clean review.
When there are no findings, the same review body says `No issues found.` This
keeps the run visible without publishing a second, redundant summary surface.
Top-level comments remain available only for content that is not the run
summary, such as a consolidated contradiction clarification or an actionable
publication failure diagnostic.

## ARM review labels

For a full, complete PR review, record the result **before** removing
`WaitForARMFeedback`:

- A Critic-verified Blocking finding warrants `ARMChangesRequested`.
- For Critic-verified actionable Warnings or Suggestions only, **never** add
  `ARMChangesRequested`: it vetoes auto-signoff. Include the plain-text line
  `ARMFeedbackDelivered: <full-40-char-session-sha>` immediately before the
  summary footer, substituting the reviewed SHA. Submit the `COMMENT` review
  at that commit, then add `ARMFeedbackDelivered`. Summarize Checks requires
  both the label and the matching review on the current head. Neither grants
  sign-off. Skip this transition on a signed-off PR or manual sign-off hold.

Never change sign-off labels or clear a human change request.

In interactive mode, propose the pair only for a plan that includes a
Critic-verified `POST-NEW` or `RESOLVE-AND-REPOST` finding. Apply it only
with human approval and only if the selected subset actually posts such a
finding. If the add fails, keep the queue label. In autonomous mode, also
reconcile active prior findings as specified in the workflow.

Scoped, incomplete, or Critic-unavailable reviews leave all ARM review labels
unchanged. If no finding is posted, keep `WaitForARMFeedback` unless another
stable ARM status is applied, such as `ARMSignedOff` or an autonomous request
for a still-active verified blocker. A summary, clarification, reply,
resolution, or overflow count is not a posted finding. Local reviews never
change labels.

## Cross-session reconciliation

The reconciliation contract is identical for every review entry point:

1. A human invokes the ARM API Reviewer in chat and later approves posting.
2. The automated workflow runs when a PR is ready for ARM review.
3. An authorized author or maintainer posts `/arm-review`.

The entry point changes who approves mutations, but it MUST NOT change how
prior feedback is discovered, matched, or reconciled. Before forming the
agreed finding set, every session MUST inventory all paginated PR discussion
surfaces:

- inline review threads and every comment in each thread, including resolved,
  outdated, and collapsed threads;
- top-level PR conversation comments (the issue-comment API surface);
- pull request review bodies, including COMMENT, APPROVE, and REQUEST_CHANGES
  reviews.

The inventory includes comments from humans, interactive agent sessions,
automated runs, and `/arm-review` runs. A valid marker plus author
`github-actions[bot]` identifies trusted workflow ownership for autonomous
resolution. Marker text alone is only attribution and MUST NOT determine
ownership or prior coverage.

### Finding identity and duplicate suppression

Match findings by semantic identity, not by author, entry point, comment type,
or exact line number. Two comments describe the same finding when they identify
the same rule or review topic, the same affected API element (JSON path,
TypeSpec model/property/operation, or equivalent file construct), and the same
underlying corrective outcome. Line movement, wording differences, severity
wording, or a missing telemetry marker do not make the finding new.

A prior comment counts as coverage only when it is actionable enough to
identify the affected element and the claimed issue or guidance. A generic
summary theme such as "naming issues were found" does not suppress a concrete
inline finding.

When actionable prior coverage exists, the new session MUST NOT post another
standalone finding. Line movement does not make the finding new, but it does
select the reconciliation action. Choose exactly one action in this order:

1. Materially incompatible guidance uses `CLARIFY-CONFLICT`.
2. A verified addressed approval exception with unchanged scope uses
   `SKIP-COVERED`, even when its inline anchor shifted.
3. An active finding whose matching inline anchor shifted uses `RESOLVE-AND-REPOST` when trusted
   workflow ownership is proven; otherwise it uses `REPLY-LINE-SHIFT`.
4. Other actionable coverage uses `SKIP-COVERED`.
5. Only a finding with no actionable coverage or contradiction uses `POST-NEW`.

For active findings, `SKIP-COVERED` applies only when no matching inline anchor
shifted. Top-level comments and review bodies have no inline anchor and can use
`SKIP-COVERED`. Resolved, outdated, or marker-free items still count as coverage
and follow the same precedence; resolution alone never establishes an addressed
exception.

### Active findings and addressed approval exceptions

Posting action and active finding state are separate decisions. `SKIP-COVERED`
means that prior discussion covers the finding; it does not mean that the
finding still blocks the current head. Preserve the original finding body,
severity, classification, and audit history when an exception is addressed.
Do not count that historical finding as an active blocker merely because its
original severity was Blocking.

For each covered finding, record the current thread resolution state, the
latest finding-specific author reply and its URL, the matching current approval
labels, and the evidence that the finding remains active or is addressed.
Evaluate the whole conversation, not only its original finding comment.

An approval exception for a same-version or published-version change,
cross-version breaking change, or OpenAPI or TypeSpec suppression is addressed
only when all of the following are verified against the pinned review:

- A current approval label in the applicable family covers this kind of
  exception: `Versioning-Approved-*` for same-version or published-version
  changes, `BreakingChange-Approved-*` for cross-version breaking changes,
  `Approved-Suppression` for OpenAPI suppressions, or
  `typespec-suppressions-approved` for TypeSpec suppressions. An unrelated
  approval label is not sufficient.
- The PR author explicitly confirmed that the approval covers this specific
  API element and change. A broad label, generic preview rationale, or request
  to ignore review is not finding-specific confirmation.
- The corresponding conversation is resolved, and no later change or
  contradictory evidence invalidates the confirmed scope at the current head.

When these conditions hold, keep the prior finding as historical coverage,
exclude it from the currently applicable Blocking count, and use `SKIP-COVERED`
without asking for the same confirmation again. An unchanged-scope exception
remains addressed when unrelated edits move its inline anchor; do not reopen,
reply merely to relocate it, or repost it. Author confirmation supplies scope
evidence for the existing approval; it does not grant approval or authorize an
unrelated change. The Critic must independently verify each condition from the
complete discussion inventory and current PR metadata.

Resolution alone is not proof of a fix or approval. A resolved thread whose
violation remains without an applicable confirmed exception still counts as
active. If approval is missing, withdrawn, contradicted, or does not cover the
current change, explain the concrete remaining gap. Apply `CLARIFY-CONFLICT`
when current guidance contradicts a prior addressed conclusion; do not silently
revive it as another standalone finding. Preserve the existing rules for
human-owned threads and incomplete discussion retrieval.

### Contradiction handling

A contradiction exists when the new session would give materially incompatible
guidance for the same semantic finding, including when it:

- says a construct is required while an earlier comment says it is forbidden;
- says a violation remains while an earlier comment says it was fixed or
  compliant;
- changes the applicable rule, severity, classification, or required fix in a
  way that changes what the author should do.

Contradictions MUST use `CLARIFY-CONFLICT`, never `POST-NEW`:

- For an inline thread, reply in that thread with the prior position, current
  evidence at the pinned session SHA, the current guidance, and why the
  conclusion changed. Do not create a second finding elsewhere.
- If the contradicted inline thread is trusted workflow-owned and the old
  guidance is no longer valid, the plan may resolve it after clarification.
  Never resolve any other thread without explicit human consent.
- For top-level comments or review bodies, post one consolidated top-level
  clarification that links every contradicted comment/review and gives the same
  evidence and supersession statement. Do not repeat the findings as separate
  new comments.

If evidence is insufficient to determine which position is correct, say so in
the clarification and leave the existing thread unresolved. Silence is not
acceptable because it leaves mutually incompatible instructions on the PR.

The Critic MUST independently verify duplicate and contradiction decisions
against the complete discussion inventory. If any discussion surface could not
be fetched, reconciliation is incomplete and follows the existing
`reconciliation skipped` failure path rather than silently defaulting to
`POST-NEW`.

## Hard rules

1. **Single source of truth.** Build each comment body **once** as the
   canonical text for that finding. The text recorded in the agreed
   finding set (and rendered to the reviewer in chat, in interactive
   mode) and the text written into the GitHub review payload **MUST**
   come from that same string -- never a reconstructed, re-summarized,
   or shortened variant.
2. **Verbatim reproduction.** When assembling the review payload
   (`POST /repos/{owner}/{repo}/pulls/{pull_number}/reviews` with inline
   `comments[]`), each `comments[].body` **MUST** contain the canonical
   text unchanged. Do **not** drop, paraphrase, collapse, or shorten:
   - the rule ID hyperlinks,
   - the code / JSON / TypeSpec blocks under **Fix:**,
   - inline examples,
   - file path / line number / JSON path citations,
   - the trailing telemetry marker (including all required fields).
     If a legitimate finding has no valid anchor in the PR diff, place that
     same complete canonical body once in the review body's `Findings on
     unchanged files` subsection. This includes unchanged lines outside the
     diff hunks of a modified file, not just files absent from the diff. This
     is a posting-surface exception, not
     permission to replace the finding with a summary theme or shortened text.
3. **No re-authoring during payload assembly.** Heredoc rebuilds,
   payload-time JSON-string escaping, multi-finding consolidation, or
   any step that involves "rewriting the body inline" is **forbidden**.
   Generate each comment body once, store it, and reference the stored
   value when building the payload. Lossless concatenation of separately
   delimited canonical bodies in the unchanged-file subsection is allowed;
   merging their content or rewriting them as one summarized finding is not.
4. **Exact one-to-one mapping.** Every finding that is posted **MUST** map to
   exactly one complete canonical entry: an inline review comment when its
   path and line can be anchored to the PR diff, or a separately delimited
   entry in the review body's unchanged-file subsection when they cannot.
   Verify the path, side, and any line range against the diff at the pinned
   base/head SHAs before queuing an inline entry. A changed filename alone is
   not proof of a valid anchor. Added lines and unchanged context lines in a
   hunk may be valid; unchanged lines outside the hunks are not. When a patch
   is missing or truncated and anchor validity cannot be established, use the
   full-body subsection rather than guessing or relying on publisher recovery.
   Never invent an anchor or modify an unrelated file to obtain one. In
   interactive mode the human-approved subset **MUST** map one-to-one to
   these posted entries; in autonomous mode every net-new finding in the
   agreed set **MUST** map one-to-one to a posted entry. Counts describe
   findings, not the number of API comment objects. The consumer
   **MUST NOT** see N findings and the PR receive N-1 (something dropped)
   or N+1 (something added). Severity tags (`🔴 Blocking`,
   `🟠 Warning`, `🔵 Suggestion`) and `[NEW]` / `[EXISTING]`
   classifications **MUST** match.
5. **Post-post verification (REQUIRED when the posting host permits it).**
   When the agent posts comments directly, it **MUST** immediately fetch the
   live comment bodies (`GET /repos/{owner}/{repo}/pulls/comments/{id}` for
   each created comment) and verify, for every comment:
   - body length matches the canonical text length (within normalisation
     tolerance for line endings only),
   - the rule ID hyperlinks are present,
   - any code-fence (` ``` `) blocks present in the canonical text are
     present in the posted body,
   - the telemetry marker containing `posted-by: arm-api-reviewer-agent`
     and the required marker fields is present.
     For entries in the review body, fetch the published review body as well
     and compare each separately delimited entry with its stored canonical
     string. Each entry must be present exactly once and retain all of the
     content and marker checks above; reviewing only the counts or themes is
     not verification of those findings.

   Posting-mode handling:
   - **Direct posting:** On any mismatch the agent **MUST** PATCH the affected
     comment(s) (`PATCH /repos/{owner}/{repo}/pulls/comments/{id}`) to restore
     the canonical text and re-verify before reporting completion to the user.
   - **Deferred safe-output posting:** A gh-aw autonomous run publishes through
     deferred `safe-outputs` after the agent has exited, so the agent cannot
     fetch the resulting comment in the same execution. In that mode it
     **MUST** submit the canonical body once as the safe-output body, without
     rebuilding or re-authoring it. Live-body verification belongs to the
     safe-output publisher or a post-publish integration check; if the host
     exposes such a hook, the same fetch and comparison above are required
     there.

6. **Failure handling.** If a finding cannot be posted or queued as-is (e.g.,
   GitHub API rejects the body, a line anchor cannot be resolved, or a safe
   output is rejected), the agent **MUST** report the discrepancy explicitly
   (to the reviewer in interactive mode, or in the run/summary output in
   autonomous mode) rather than silently posting a shortened or altered
   variant.
7. **Resolving addressed findings (autonomous mode).** When a
   previously **trusted workflow-owned** finding's violation has been fixed in the
   current head SHA, the agent **MUST** reply to the thread noting the
   fix **and** resolve that review thread, so the PR's unresolved-thread
   count reflects only live issues. Constraints:
   - Only threads with a structurally valid marker authored by
     `github-actions[bot]` may be resolved. The agent **MUST NOT** resolve
     marker-only or other human-authored threads, nor `[EXISTING]` findings it
     did not originate.
   - Partial fixes (violation reduced but not eliminated) **MUST** stay
     open -- do not resolve.
   - Resolution is idempotent: if a later push reintroduces the violation, the
     next session treats the resolved thread as prior coverage. Reply there or
     use the applicable line-shift/conflict action when possible; post a
     replacement only when the old thread cannot accurately carry the current
     location or guidance.
   - Resolution and the accompanying reply are attributed to the
     workflow's `github-token` identity (see the workflow's Required
     Secrets); they do **not** count against the inline-comment budget.
     In **interactive mode** the agent does not resolve threads on its own;
     it surfaces addressed findings to the human, who decides.

## Examples

**Negative (do NOT do):** Show the reviewer a finding with a JSON
code-block under **Fix:**, then build a multi-comment payload heredoc
that omits the code-block to keep the JSON string short.

**Positive (DO):** Build each finding's body string once with
hyperlinks, code blocks, and marker included; serialize that exact
string into the `body` field of each `comments[]` entry in the review
payload; after posting, re-fetch each comment and confirm the live body
matches.

## Telemetry-marker degradation

Telemetry marker assembly failures **MUST NOT** block posting; fall back
per the [protocol telemetry fallback policy](../../../agents/protocols/arm-api-review-critic.protocol.md#telemetry-fallback-policy-load-bearing).
A degraded marker still satisfies parity as long as the agreed-set
body and the posted body carry the **same** marker bytes.
