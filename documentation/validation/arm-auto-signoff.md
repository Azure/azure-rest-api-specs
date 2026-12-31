# ARM sign-off and human escalation

## Review queue

ARM on-call: check the [public queue](https://github.com/Azure/azure-rest-api-specs/pulls?q=is%3Aopen+is%3Apr+%28label%3AARMHumanReviewRequired+OR+%28draft%3Afalse+label%3AARMReview+label%3AWaitForARMFeedback+-label%3ANotReadyForARMReview+-label%3AARMChangesRequested+-label%3AARMSignedOff%29%29)
and [private queue](https://github.com/Azure/azure-rest-api-specs-pr/pulls?q=is%3Aopen+is%3Apr+%28label%3AARMHumanReviewRequired+OR+%28draft%3Afalse+label%3AARMReview+label%3AWaitForARMFeedback+-label%3ANotReadyForARMReview+-label%3AARMChangesRequested+-label%3AARMSignedOff%29%29).
Triage escalations first, then review the routine queue in order. Do not re-review
auto-signed-off PRs as routine work. The escalation branch deliberately includes
signed-off PRs, even while automation is reconciling the labels.

```text
is:open is:pr (label:ARMHumanReviewRequired OR (draft:false label:ARMReview label:WaitForARMFeedback -label:NotReadyForARMReview -label:ARMChangesRequested -label:ARMSignedOff))
```

`ARMHumanReviewRequired` **blocks merging**, even with `ARMSignedOff`. It is
not a request for another AI review. `WaitForARMFeedback` is the routine queue
label; `ARMManualSignoffRequired` is a separate veto for manual coverage
(for example, an oversized PR), not evidence of a NEW Blocking finding.

## State transitions

These transitions apply to PRs ready for ARM review. The [ARM API Reviewer](../api-reviewer-agent.md)
reviews ARM, TypeSpec, RPC and general API guidance. Only a full, complete review
with a Critic-verified, still applicable **NEW Blocking** finding escalates.
NEW means introduced by the PR, not merely posted for the first time.

| Current state and event | Action and owner | Result |
| --- | --- | --- |
| Ready, no approval, request or escalation | Summarize Checks adds `WaitForARMFeedback`. | Routine review. |
| Current head passes [all sign-off checks](../../.github/workflows/src/arm-auto-signoff/README.md#signoff-policy), no veto | Universal adds `ARMSignedOff` + `ARMAutoSignedOff`. Summarize Checks removes `WaitForARMFeedback`. | Automated approval; out of queue. |
| NEW Blocking finding, before or after sign-off | Trusted reviewer job adds protected `ARMHumanReviewRequired`. It never writes approval or clears reviewer decisions. | Merge blocked; on-call decides. |
| Automated approval already present when a reviewer adds `ARMChangesRequested` or an escalation arrives | Universal and Summarize Checks remove `ARMSignedOff` **before** its automation markers. They preserve feedback and remove `WaitForARMFeedback`. | No automatic approval; author responds to requested changes, on-call handles any escalation. |
| Feedback or escalation present when auto-signoff finishes | Universal refuses the grant. Update Labels rechecks the live head, ownership, vetoes and current statuses before applying delayed grants or revocations. Summarize Checks repairs a concurrent grant as above. | Same result regardless of event order. |
| Human adds `ARMSignedOff` without a marker | Universal leaves it alone. Without escalation, Summarize Checks clears `ARMChangesRequested` and `WaitForARMFeedback`. | Manual approval. With escalation, approval and any changes request remain recorded but merge stays blocked. |
| Existing Blocking findings only | The semantic check reports `Changes requested` but the reviewer adds no escalation label. | No automatic sign-off; manual approval and existing holds are unchanged. |
| Only Warnings or Suggestions; clean or downgraded rerun | No escalation or direct change to sign-off. The reviewer cannot clear prior feedback. | Existing holds persist; normal eligibility checks still apply. |
| `ARMChangesRequested` removed after responding | A write-authorized user requests re-review. Summarize Checks restores `WaitForARMFeedback` only if ready, unsigned and not escalated. | No automatic approval while another veto remains. |
| Authorized reviewer clears `ARMHumanReviewRequired` after recording a decision | Re-evaluate the remaining labels and current-head checks. | Manual approval stands; otherwise outstanding changes still veto automation, or normal eligibility resumes. |

`ARMAutoSignedOff-IncrementalTSP` and `ARMAutoSignedOff-Trivial` also indicate
automation ownership. Universal replaces eligible legacy markers with
`ARMAutoSignedOff`. Removing only `ARMSignedOff` is not a veto: Universal can
restore it if eligible. Removing all markers while retaining approval is a
**human takeover**, not a revocation. Only an authorized reviewer should do this.
To require manual sign-off instead, add `ARMManualSignoffRequired`. A push or
rerun does not clear a hold. Removing a veto triggers evaluation, not approval:
a failed semantic status still requires a passing review of the current head
or an explicit human sign-off.

## Record a human decision

Only `arm-api-reviewers` or a [global approver](../../.github/protected-labels.md)
may clear `ARMHumanReviewRequired`. Authors should reply with evidence, not
remove the hold. On-call must check each finding against the current head and
leave a PR or thread reply linking the finding and identifying the reviewed SHA:

- **Confirmed and unresolved:** request changes with `ARMChangesRequested`,
  withdraw any obsolete manual approval, and keep the hold.
- **Fixed:** link the fixing commit and explain what was verified.
- **Downgraded or not applicable:** cite the rule and base/head evidence,
  corrected severity or approved exception. A resolved thread or clean rerun
  alone is insufficient.

After deciding **all** blockers, record whether to approve manually or return
to normal checks. Clear resolved change requests and remove the escalation last.
An explicit `/arm-review` can supply fresh evidence without clearing the hold.
The protected-label policy restricts who can remove it; the evidence check is
the reviewer's responsibility.

For audit, correlate the finding's `rule`, `severity`, `classification`, `critic`
and `head-sha` marker with the `ARM Semantic Review` run/attempt and escalation
log. Universal logs the triggering actor, label action and sign-off decision.
Use the PR timeline and linked reviewer reply for the human disposition; do not
infer approval or resolution from a missing label.
