# Preparation and Deterministic Analysis

Use a work directory that is not assessed source. The deterministic coordinator
owns repository inspection, comparison resolution, changed-file and project
discovery, dependency preflight, and sparse workspace creation.

For every fresh assessment, invoking the coordinator is the first operational
command. Do not first run `git status`, `git diff`, `git fetch`, `git worktree`,
`gh pr`, `gh api`, recursive searches, dependency checks, or manual project
discovery. If it returns a blocker, run only diagnostics needed for that
blocker.

For local assessment, use an explicitly supplied baseline ref or commit ID. If
none was supplied, ask the user to confirm `origin/main` (recommended) or
provide another ref/commit ID, using the host's user-question tool when
available. Wait for confirmation rather than accepting the script default.
This is a gate before preflight, merge-base commands, work-directory creation,
or analysis; approval to assess does not confirm a baseline. If the selected
baseline cannot be resolved, request a valid ref. If confirmation is
unavailable, report a blocker. The baseline question is the only action allowed
before the coordinator, which must run next after the answer.

For a PR, pass its URL or number directly. The coordinator resolves actual
base/head commits, fetches only missing refs, derives TypeSpec scope, and
creates the sparse checkout.

The coordinator captures committed, staged, unstaged, and relevant untracked
TypeSpec changes; creates service-scoped sparse base/current worktrees; selects
one API version per side; compiles each affected project independently with
AutoRest and TCGC using that pair; runs analyzers; records compiler-derived
documentation presence; calculates deterministic hunk coverage; writes bounded
`model-input.json` once; and builds `agent-workspace`.

Dependency installation always uses pnpm with a frozen lockfile, lifecycle
scripts and pnpm hooks disabled. Native pnpm revisions use their exact
`packageManager` version. Historical npm revisions are supported: the
coordinator imports their `package-lock.json` with the assessment host's pinned
pnpm, rejects newly resolved dependency versions, and verifies the installed
toolchain against the original lockfile. It never substitutes current/head
dependencies for a historical baseline.

Complete environments are cached outside assessment outputs and shared only
when all installation inputs match. Local packages are copied from the selected
revision, not linked to the user's mutable checkout. Base/current worktrees
attach the prepared `node_modules` through directory links. Use `--cache-dir`
or `AZSDK_ASSESSMENT_CACHE_DIR` to override the OS user-cache location. Cache
cleanup is manual; remove a cache only after assessments using it have stopped.

For head, select the newest newly added API version, otherwise its latest
version. When no version was added and that head version exists in base, compile
base and head with that same version. When head adds a version, select base's
latest stable version. For preview-only services, select the latest preview
declared in the comparison base strictly before the target, excluding versions
first introduced by this PR. If it remains declared in head, project both
versions from head. If the selected previous version is missing from head,
record baseline `availability: "unavailable-in-head"` and compile only
head@target with AutoRest and TCGC. Do not compile a historical base baseline or
choose an older surviving replacement. Preserve the existing-project
classification, new-api-version mode, planned versions, head-source selections,
and discovered version sets.
Record each role's source revision, full commit SHA, version, and selection
reason in the manifest and report. Never substitute a different revision after
an arbitrary compiler failure. Only explicit discovered absence activates this
existing-project target-only path; discovery and compilation failures remain
blockers. A true new project has no prior contract, which is not the same as an
unavailable head projection.

Reuse target-only Semantic analysis with the real base-to-head TypeSpec source
diff. Continue Azure Guidelines (full mode only) and compiler-driven Documentation Completeness
when their own evidence is ready. Missing before artifacts must not imply
historical operation absence or compatibility. REST/downstream skip candidates
and inference for this project and report not-assessed/unknown/blocked; safety
remains limited to these two dimensions. Mixed projects retain available
comparisons and findings, while missing-baseline hunks cannot become no-impact.

## Commands

The coordinator accepts `--assessment-mode full|fast` (default `full`).
Pass `--assessment-mode fast` for an explicitly requested fast assessment.
Invalid modes fail before output creation or Git resolution. The manifest,
bounded model input, agent index, no-change/blocked outputs and final assessment
retain the mode. Fast omits Guidelines work, not source comparison, compiler
evidence, inference, source association or Documentation Completeness.

The coordinator verifies and, when necessary, installs the skill's own locked
dependencies before loading the assessment implementation. Do not run a
separate dependency-install command.

For local code, set values using the confirmed baseline:

```powershell
$Repo = $PWD
$Base = "<resolved-baseline-ref-or-commit>"
$Specification = "<project-or-spec-root>"
$Work = "<work-directory>"
$Skill = Join-Path $Repo ".github\skills\azure-typespec-assessment"

node (Join-Path $Skill "scripts\run-assessment-analysis.ts") `
  --repo $Repo --base $Base --specification $Specification --output $Work
```

For a PR, run directly without separate metadata or checkout commands:

```powershell
$Repo = $PWD
$Work = "<work-directory>"
$Skill = "<azure-typespec-assessment-skill-directory>"

node (Join-Path $Skill "scripts\run-assessment-analysis.ts") `
  --repo $Repo --pr "<pull-request-url-or-number>" --output $Work
```

For an immutable comparison not identified by a PR:

```powershell
node (Join-Path $Skill "scripts\run-assessment-analysis.ts") `
  --repo $Repo --base "<base-ref-or-commit>" --head "<head-ref-or-commit>" `
  --output $Work
```

`--specification` is optional for PR and explicit-head modes; omitted scope is
derived from changed TypeSpec service roots. Do not use a full checkout or run
dimension analyzers against different inputs. Stop on the coordinator's
no-change result. If every active dimension is blocked, preserve the blocked
`not-assessed` result without Agent judgment. If only some are blocked, judge
ready items and retain every blocker reason.

Sparse compilation worktrees include the selected service analysis roots plus
`eng/typespec-rulesets`, so pnpm resolves the repository workspace package from
the base or head revision being compiled. The support root is checkout-only:
change discovery, project discovery, local-import boundaries, Semantic intent
scope, and reported `changedFiles` remain restricted to the selected service
roots.

The existing revision-local TCGC compiler pass runs through the assessment
adapter. It emits the normal `tcgc-output.yaml` and a small provenance sidecar
from the same SDK context, before TCGC removes raw compiler template arguments.
Do not add a second compile or copy provenance from the active checkout.
