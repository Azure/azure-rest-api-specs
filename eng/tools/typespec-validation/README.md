# TypeSpec Validation

Run from the repository root after installing dependencies with `pnpm install`:

```sh
pnpm tsv --help
pnpm tsv specification/<service>/<project>
pnpm tsv specification/<service>/<project> --check
pnpm tsv --all
pnpm tsv --all --fix
pnpm tsv --all --concurrency=2
pnpm tsv --all specification/<service> --shard=1/3
pnpm tsv --changed
pnpm tsv --changed --fix
pnpm tsv --changed --concurrency=2
pnpm tsv --changed --base=origin/main --head=HEAD --dry-run
```

TSV uses `pathe` for path operations and normalizes separators to `/` on every
platform. Use ordinary relative paths or absolute drive-qualified Windows paths.
Native Windows UNC, drive-relative, and case-insensitive path-comparison semantics
are not preserved; backslashes are treated as separators even on POSIX.

Use `--help` (or `-h`) to see all command-line options without running validation.
For single-project validation, pass the folder and optional JSON context for rules
and suppressions as positional arguments:

```text
pnpm tsv <folder> [context-json]
```

Successful single-project runs print only the final rule-count summary. Errors
and warnings remain visible. When validation stops early, the summary includes
rules that were not run. A blank line separates preceding diagnostics or verbose
output from the summary; quiet successful runs have no leading blank line.

The summary uses green for passed rules, bold red for failures, yellow for
warnings, and gray for skipped, suppressed, or not-run counts. Separators are
dimmed so the results stand out; plain-text output keeps the same information.

```text
9 passed | 3 skipped
```

With `--verbose` (or `-v`), each rule also gets a compact completion indicator:
checkmark for pass, cross for failure, `!` for a non-failing warning, and `-` with
a label for skipped/suppressed rules. Verbose output also includes configuration/import details,
routine skip reasons, successful compiler/formatter output, emitted-file
inventories, Git status, command traces, and changed-file discovery:

```sh
pnpm tsv specification/<service>/<project> --verbose
pnpm tsv --changed --verbose
pnpm tsv --all specification/<service> --verbose
```

Rule errors, actionable warnings, and CI annotations remain visible without this
flag. Existing `DEBUG` environment selections are respected; TSV does not enable
Git tracing merely by being imported.

Rule findings use TypeSpec-style formatting with a stable `tsv/` diagnostic code,
an affected file or directory, and fix guidance when available:

```text
specification/example/data-plane/Example/tspconfig.yaml - error tsv/emit-autorest: The default emit list must include "@azure-tools/typespec-autorest".
  help: Add "@azure-tools/typespec-autorest" to "emit".
```

Parser errors and invalid imports include line/column locations and a source
excerpt. Diagnostics go to stderr; use `2>&1` to capture them together with stdout.
Colors are enabled in terminals and GitHub Actions; `NO_COLOR` disables them and
takes precedence over `FORCE_COLOR`. `FORCE_COLOR=1` enables colors for redirected
output, while `FORCE_COLOR=0` disables them.

Validation still stops after the first failed rule in each project, and batch
runs continue to later projects. Suppression rule names are unchanged.

Compiler and formatter failures retain their native diagnostic codes, source
excerpts, and colors, reported once beneath a TSV command-failure diagnostic.
Unexpected output from successful commands also remains visible. Successful
compiler banners, progress messages, and emitted-file lists are debug-only.
In fix mode, if compilation or formatting changes files, TSV shows an indented cyan file list,
the Git diff, and the command to fix them. The diff includes staged, unstaged, and
untracked files under the project's service folder and retains Git's colors when
color output is enabled. `--verbose` also includes Git status.

TSV still captures `tsp compile --list-files` internally to detect stale generated
Swagger files. Hiding that inventory in normal output does not disable the check.

PR policies, including SDK API-version pin checks, run separately through
[Spec Change Policies](../spec-change-policies/README.md). TSV validates project
correctness; it does not enforce policies based on versions added by a PR.

### Experimental unused-suppression audit

Use `--check-unused-suppressions` to fail on supported project-specific
`suppressions.yaml` exemptions that no longer hide a failure:

```sh
pnpm tsv specification/<service>/<project> --check-unused-suppressions
pnpm tsv --all --check-unused-suppressions
pnpm tsv --changed --check-unused-suppressions
```

The audit is opt-in and is not enabled in CI.

The audit evaluates suppressed `FolderStructure`, `EmitAutorest`, `ServiceYaml`,
and `ClientTspImport` checks without applying fixes. It also evaluates suppressed
`SdkTspConfigValidation` sub-rules, including wildcard key patterns. An assessed
check that passes produces a `tsv/unused-suppression` error at its YAML entry's
line and column and makes validation exit nonzero. Suppressed failures remain
suppressed. Errors thrown only while auditing are reported as non-failing
`tsv/suppression-audit-incomplete` warnings. Shared suppressions whose paths may
cover multiple projects are not audited and produce a non-failing
`tsv/suppression-audit-skipped-shared` warning; split them into project-specific
entries to enable auditing. Only entries with one literal path resolving to the
evaluated project folder or `tspconfig.yaml`, respectively, are audited.

SDK sub-rule patterns are assessed separately. A wildcard is reported only when
all applicable matching validators pass and at least one is applicable;
definitively inapplicable validators do not block the finding.
Unused-suppression findings do not prevent later rules from running, but ordinary
validation failures still stop project validation.

Batch failure instructions include `--check-unused-suppressions` when it was set.

This audit does not assess whole-tool exemptions, whole-SDK-config exemptions,
`MustUseV2` or `ExtraSwagger` sub-rules, file-specific `DisallowedFileTypes`
exemptions, unknown rule/key names, or paths that no longer exist. Checks skipped
as inapplicable or not reached after an earlier failure are not classified as
unused. Inactive conditional entries and suppressions owned by other tools are
also left alone. Dry runs do not evaluate suppressions.

In GitHub Actions, both TSV workflows enable `--verbose` when debug logging is
enabled. To diagnose a run without changing the normal default, choose
**Re-run jobs > Enable debug logging**, or run:

```sh
gh run rerun <run-id> --debug --repo Azure/azure-rest-api-specs
```

The `DisallowedFileTypes` rule only allows `.tsp`, `.json`, `.yaml`, `.yml`, and
`.md` files (case-insensitive), plus `.gitignore` and `.gitkeep`, anywhere under
the project's service folder (`specification/<service>/`), including shared files
and sibling projects. Scripts, tests, and other tooling in any language must live
outside the specification folder. The rule checks the current filesystem, not Git
history, in single-project, `--all`, and `--changed` validation, so existing and
uncommitted files are checked too. Installed `node_modules`, `.git` directories,
and files ignored by Git are excluded.
File-specific `TypeSpecValidation` suppressions with `rules: [DisallowedFileTypes]`
can grandfather existing files without allowing new files in the same service.

The `UnifiedExamples` rule rejects authored JSON files under a project's `examples/`
directory, including per-version subdirectories. Author examples in `examples.yaml`
or `examples/<Interface>.yaml` instead. Generated JSON examples under `stable/` and
`preview/` remain supported and are not checked by this rule.

Existing legacy projects are grandfathered by exact project paths in
`specification/suppressions.yaml` with `rules: [UnifiedExamples]`, except AWS Connector,
which uses the service-wide `awsconnector/**` exemption. Other new projects and
already-migrated projects have no exemption. When migrating a legacy project, remove
its suppression along with its authored JSON examples. TSV rejects stale suppressions
once unified YAML is present, preventing migrated projects from reverting to JSON.
The rule checks the current filesystem in every validation mode without Git history.

`--changed` compares committed changes between `--base` (default `HEAD^`) and
`--head` (default `HEAD`). It validates the current checkout, not a separate
checkout of `--head`. Uncommitted changes do not affect project selection.

For changes under `specification/<service>/`, it discovers every project in that
service folder, including sibling and nested projects. Deleted files still select
their service when it exists; deleted service folders are skipped. Projects are
deduplicated and sorted before validation.

Changes to core tooling, root configuration, shared common types, or the root
suppression file trigger all-project validation. Skill files under `.github/skills/`,
ARM lease metadata, and `eng/common` do not trigger this fallback. Skill-only changes
select no service projects and succeed without running service validation. Mixed changes
still select affected services or trigger all-project validation when core files change.
Use `--ignore-core-files` to disable the fallback. The PR workflow enables the
fallback only for PRs targeting `main`
or `RPSaaSMaster`; other target branches pass `--ignore-core-files`.

Changed-project validation retains the base/head commits in the suppression context.
`TypeSpecValidationAll` suppressions apply only to `--all` or a core-file fallback,
not scoped changed-project runs. An empty changed-project selection succeeds;
an empty all-project selection fails.

`--shard=<index>/<count>` is available only with `--all`, uses one-based indices,
and balances the sorted project list before suppressions. Each shard requires
its own checkout.

`--concurrency=<count>` controls the maximum number of project processes for
`--all` and `--changed` in check mode. It accepts a positive safe integer and defaults to `1`
locally. In GitHub Actions (`GITHUB_ACTIONS=true`), check-mode batch runs default to twice
Node's `os.availableParallelism()` (for example, `8` processes on a 4-CPU runner).
An explicit `--concurrency` overrides either default.
Fix mode runs sequentially because formatter scopes can overlap;
`--fix` cannot be combined with a concurrency greater than `1`.
Sibling projects can run concurrently in the same checkout. Each project's
output stays in one group, printed when it completes; final failure lists remain
in discovery order. Validation failures do not stop other projects. Process
launch errors, unexpected termination, or interruption stop scheduling and
terminate active children.

`--dry-run` lists the selected projects and context without validating or changing
files. It works with `--all` and `--changed`.

Batch validation is check-only by default. It compares
emitted contents with the checkout and checks formatting without saving files
or creating output directories. Findings list affected files and commands to fix
them. Ignored untracked outputs are not treated as missing generated files;
tracked outputs are checked even if they match an ignore rule.

Use `--fix` to apply and retain updates during `--all` or `--changed` validation.
Single-project validation still applies fixes by default; pass `--check` to
check a single project without modifying files. `--check` and `--fix` cannot
be combined.

Fix mode keeps the existing failure-on-change behavior: applying updates does
not turn the validation result into a success. The first failed rule still
stops that project's remaining rules, and batch runs continue to other projects.
Run `pnpm tsv <project>`, a batch command with `--fix`, or the reported
compiler/formatter command to apply fixes.

Rules receive an optional execution-options object through
`execute(folder, logger, { fix })`. Rules check files by default (`fix: false`);
rules that support fixes can apply them when `fix` is true. Validation-only
rules continue checking normally in either mode.

`--git-clean` optionally requires the entire checkout to be clean once before
batch validation, including staged, unstaged, and untracked changes. It never
restores or deletes files, and ignored files remain untouched. `--dry-run`
disables this check. Do not edit files concurrently if you need a consistent
validation baseline.
