---
name: "Generated .NET SDK Review and TypeSpec Remediation (Report-Only)"
description: Review generated .NET SDK changes and translate findings into TypeSpec remediation guidance.
on:
  workflow_dispatch:
    inputs:
      input_run_id:
        description: "SDK Validation - .NET Naming Review Input run ID"
        required: true
        type: string
      input_run_attempt:
        description: "Input run attempt that uploaded the review artifacts"
        required: true
        type: string
  roles: [admin, maintainer, write]
  bots: ["github-actions[bot]"]
  permissions:
    actions: read
  steps:
    - id: find-input
      name: Find validated SDK review input
      uses: actions/github-script@3a2844b7e9c422d3c10d287c895573f7108da1b3 # v9.0.0
      env:
        INPUT_RUN_ATTEMPT: ${{ github.event.inputs.input_run_attempt }}
        INPUT_RUN_ID: ${{ github.event.inputs.input_run_id }}
      with:
        script: |
          // Dispatch inputs are caller-controlled. Only read artifacts from a default-branch
          // run of the handoff workflow in this repository.
          const parseId = (value, label) => {
            if (!/^[1-9]\d*$/.test(value ?? "") || !Number.isSafeInteger(Number(value))) {
              throw new Error(`Invalid ${label}: ${JSON.stringify(value)}`);
            }
            return Number(value);
          };
          const runId = parseId(process.env.INPUT_RUN_ID, "input run ID");
          const runAttempt = parseId(process.env.INPUT_RUN_ATTEMPT, "input run attempt");
          const { data: run } = await github.rest.actions.getWorkflowRun({
            ...context.repo,
            run_id: runId,
          });
          const repository = context.payload.repository;
          if (
            run.repository.id !== repository.id ||
            run.path !== ".github/workflows/sdk-validation-dotnet-review-handoff.yaml" ||
            run.event !== "check_run" ||
            run.head_branch !== repository.default_branch ||
            runAttempt > (run.run_attempt ?? 0)
          ) {
            throw new Error(
              `Run ${runId} attempt ${runAttempt} is not a default-branch SDK review input run`,
            );
          }
          core.setOutput("run_id", String(runId));
          const attemptSuffix = `-attempt-${runAttempt}`;
          const response = await github.rest.actions.listWorkflowRunArtifacts({
            owner: context.repo.owner,
            repo: context.repo.repo,
            run_id: runId,
            per_page: 100,
          });
          const currentAttemptArtifacts = response.data.artifacts.filter(
            (artifact) =>
              !artifact.expired &&
              artifact.name.endsWith(attemptSuffix),
          );
          const inputArtifacts = currentAttemptArtifacts.filter((artifact) =>
            artifact.name.startsWith("sdk-naming-review-input-build-"),
          );
          const publicationContextArtifacts = currentAttemptArtifacts.filter((artifact) =>
            artifact.name.startsWith("sdk-review-publication-context-build-"),
          );
          if (inputArtifacts.length > 1) {
            throw new Error(`Expected at most one validated SDK review input, found ${inputArtifacts.length}`);
          }
          if (publicationContextArtifacts.length > 1) {
            throw new Error(`Expected at most one trusted publication context, found ${publicationContextArtifacts.length}`);
          }
          const inputArtifact = inputArtifacts[0];
          const publicationContextArtifact = publicationContextArtifacts[0];
          const inputBuildId = inputArtifact?.name.match(
            /^sdk-naming-review-input-build-(\d+)-attempt-\d+$/,
          )?.[1];
          const publicationContextBuildId = publicationContextArtifact?.name.match(
            /^sdk-review-publication-context-build-(\d+)-attempt-\d+$/,
          )?.[1];
          const pairMatches =
            inputBuildId !== undefined &&
            publicationContextBuildId !== undefined &&
            inputBuildId === publicationContextBuildId;
          core.setOutput("has_input", inputArtifact ? "true" : "false");
          core.setOutput("has_publication_context", publicationContextArtifact ? "true" : "false");
          core.setOutput("pair_matches", pairMatches ? "true" : "false");
          core.setOutput("artifact_name", inputArtifact?.name ?? "");
          core.setOutput(
            "publication_context_artifact_name",
            publicationContextArtifact?.name ?? "",
          );
    - name: Download trusted publication context
      if: steps.find-input.outputs.has_publication_context == 'true'
      uses: actions/download-artifact@v8
      with:
        name: ${{ steps.find-input.outputs.publication_context_artifact_name }}
        path: /tmp/gh-aw/sdk-review-publication-context
        github-token: ${{ secrets.GITHUB_TOKEN }}
        run-id: ${{ steps.find-input.outputs.run_id }}
    - name: Preserve trusted publication context
      if: steps.find-input.outputs.has_publication_context == 'true'
      uses: actions/upload-artifact@v7
      with:
        name: sdk-review-publication-context-${{ github.run_id }}-attempt-${{ github.run_attempt }}
        path: /tmp/gh-aw/sdk-review-publication-context/sdk-review-publication-context.json
        if-no-files-found: error
        retention-days: 7
    - id: validate-input-pair
      name: Validate trusted review input pair
      if: >-
        steps.find-input.outputs.has_input == 'true' ||
        steps.find-input.outputs.has_publication_context == 'true'
      uses: actions/github-script@v9
      with:
        script: |
          if (process.env.PAIR_MATCHES !== "true") {
            throw new Error("Validated SDK review input and publication context are missing or mismatched");
          }
          core.setOutput("ready", "true");
      env:
        PAIR_MATCHES: ${{ steps.find-input.outputs.pair_matches }}
jobs:
  pre-activation:
    outputs:
      artifact_name: ${{ steps.find-input.outputs.artifact_name }}
      has_input: ${{ steps.validate-input-pair.outputs.ready || 'false' }}
      input_run_id: ${{ steps.find-input.outputs.run_id }}
  agent:
    needs: pre-activation
if: >-
  github.repository == 'Azure/azure-rest-api-specs' &&
  needs.pre_activation.outputs.has_input == 'true'
concurrency:
  group: generated-dotnet-sdk-review-${{ github.event.inputs.input_run_id }}
  cancel-in-progress: false
permissions:
  actions: read
  contents: read
  copilot-requests: write
checkout:
  sparse-checkout: |
    .github/workflows/scripts/prepare-sdk-review-workspaces.ts
    .github/workflows/src/sdk-validation-dotnet-review-result.ts
    .github/workflows/src/sdk-validation-typespec-remediation-result.ts
engine:
  id: copilot
  args: ["--excluded-tools=task"]
  concurrency:
    group: "gh-aw-copilot-${{ github.workflow }}"
    queue: max
model: gpt-5.6-sol
timeout-minutes: 30
max-ai-credits: 1000
steps:
  - name: Download validated SDK review input
    uses: actions/download-artifact@v8
    with:
      name: ${{ needs.pre_activation.outputs.artifact_name }}
      path: /tmp/gh-aw/sdk-review-input
      github-token: ${{ secrets.GITHUB_TOKEN }}
      run-id: ${{ needs.pre_activation.outputs.input_run_id }}
  - name: Reconstruct generated SDK workspaces
    env:
      SDK_REVIEW_INPUT_ROOT: /tmp/gh-aw/sdk-review-input
      SDK_REVIEW_WORKSPACE_ROOT: /tmp/gh-aw/sdk-review-workspaces
      SDK_REVIEW_SKILL_INSTALL_ROOT: ${{ github.workspace }}/.github/skills/code-review
    run: node .github/workflows/scripts/prepare-sdk-review-workspaces.ts
  - name: Upload trusted SDK review context
    uses: actions/upload-artifact@v7
    with:
      name: sdk-review-trusted-context-${{ github.event.inputs.input_run_id }}-attempt-${{ github.run_attempt }}
      path: |
        /tmp/gh-aw/sdk-review-workspaces/sdk-review-context.json
        /tmp/gh-aw/sdk-review-input/typespec-review-context.json
      if-no-files-found: error
      retention-days: 7
network:
  allowed:
    - defaults
    - github
tools:
  bash:
    - cat
    - find
    - git
    - grep
    - head
    - jq
    - ls
    - nl
    - pwd
    - python
    - sed
    - sort
    - tail
    - wc
  cli-proxy: false
safe-outputs:
  create-issue: false
  report-failure-as-issue: false
  report-failed-jobs: false
  report-incomplete: false
  report-missing-data: false
  report-missing-tool: false
  jobs:
    publish-sdk-review:
      description: "Validate and publish the generated SDK review result"
      if: needs.detection.outputs.detection_success == 'true'
      runs-on: ubuntu-slim
      permissions:
        actions: read
        contents: read
      inputs:
        result:
          description: "The complete generated SDK review result as a JSON object string"
          required: true
          type: string
        remediation_result:
          description: "The complete TypeSpec remediation result as a JSON object string"
          required: true
          type: string
      steps:
        - name: Checkout trusted validator
          uses: actions/checkout@v7
          with:
            sparse-checkout: |
              .github/shared/src/markdown.ts
              .github/workflows/src/sdk-validation-dotnet-review-result.ts
              .github/workflows/src/sdk-validation-typespec-remediation-result.ts
            persist-credentials: false
        - name: Download trusted SDK review context
          uses: actions/download-artifact@v8
          with:
            name: sdk-review-trusted-context-${{ github.event.inputs.input_run_id }}-attempt-${{ github.run_attempt }}
            path: ${{ runner.temp }}/sdk-review-final
        - name: Validate SDK review and TypeSpec remediation results
          uses: actions/github-script@v9
          env:
            SDK_REVIEW_RESULT_ROOT: ${{ runner.temp }}/sdk-review-final
          with:
            script: |
              const { readFile, writeFile } = await import("node:fs/promises");
              const {
                parseSdkReviewSafeOutput,
                validateSdkReviewResult,
              } = await import(
                "${{ github.workspace }}/.github/workflows/src/sdk-validation-dotnet-review-result.ts"
              );
              const { validateTypeSpecRemediationResult } = await import(
                "${{ github.workspace }}/.github/workflows/src/sdk-validation-typespec-remediation-result.ts"
              );
              const root = process.env.SDK_REVIEW_RESULT_ROOT;
              const [contextText, typeSpecContextText, outputText] = await Promise.all([
                readFile(`${root}/sdk-review-workspaces/sdk-review-context.json`, "utf8"),
                readFile(`${root}/sdk-review-input/typespec-review-context.json`, "utf8"),
                readFile(process.env.GH_AW_AGENT_OUTPUT, "utf8"),
              ]);
              const output = JSON.parse(outputText);
              const { result, remediationResult } = parseSdkReviewSafeOutput(output);
              const validatedReport = validateSdkReviewResult(
                JSON.parse(contextText),
                result,
              );
              const normalizedRemediation = validateTypeSpecRemediationResult(
                JSON.parse(contextText),
                result,
                JSON.parse(typeSpecContextText),
                remediationResult,
              );
              await Promise.all([
                writeFile(
                  `${root}/sdk-review-result.json`,
                  `${JSON.stringify(result, null, 2)}\n`,
                  "utf8",
                ),
                writeFile(`${root}/sdk-review-result.md`, validatedReport, "utf8"),
                writeFile(
                  `${root}/typespec-remediation-result.json`,
                  `${JSON.stringify(normalizedRemediation.result, null, 2)}\n`,
                  "utf8",
                ),
                writeFile(
                  `${root}/typespec-remediation-result.md`,
                  normalizedRemediation.report,
                  "utf8",
                ),
              ]);
        - name: Upload validated SDK review result
          uses: actions/upload-artifact@v7
          with:
            name: sdk-review-result-workflow-${{ github.event.inputs.input_run_id }}-attempt-${{ github.run_attempt }}
            path: ${{ runner.temp }}/sdk-review-final
            if-no-files-found: error
            retention-days: 7
  noop:
    report-as-issue: false
---

# Generated .NET SDK Review

Execute the canonical `azure-sdk-for-net` code-review skill against the
reconstructed generated SDK changes. This run is report-only. Do not post,
update, label, approve, or otherwise mutate any GitHub pull request.

1. Read `/tmp/gh-aw/sdk-review-workspaces/sdk-review-context.json`.
2. Read the canonical skill file identified by `canonicalSkill.skillPath`, then
   follow that skill and its referenced repository rules.
3. Review every workspace in `workspaces`. Treat each workspace as an
   independent generated SDK change based on its exact `baselineCommitSha`.
4. Use each package's `changedFiles` as the review scope, but inspect unchanged
   surrounding package source, project files, and repository configuration when
   the canonical skill requires context.
5. Report only reproducible, high-confidence defects. Do not invent an SDK PR or
   assume prior SDK review discussion exists. Drop findings that depend on
   unperformed compilation or overload-resolution checks. This workflow has no
   `dotnet` or NuGet access, so do not report those behaviors from source
   inspection alone.
6. Prepare the SDK review result using this shape:

```json
{
  "schemaVersion": 1,
  "status": "completed",
  "skillRevision": "<canonical skill commit SHA>",
  "source": {
    "specPrNumber": 123,
    "specHeadSha": "<spec commit SHA>"
  },
  "reviews": [
    {
      "baselineCommitSha": "<SDK baseline commit SHA>",
      "packages": ["Azure.ResourceManager.Example"],
      "findings": [
        {
          "severity": "high|medium|low",
          "file": "sdk/.../GeneratedFile.cs",
          "line": 123,
          "title": "Short finding title",
          "description": "Concise technical explanation"
        }
      ]
    }
  ]
}
```

If no findings remain after applying the canonical skill's confidence gate,
include an empty `findings` array.

7. Read `/tmp/gh-aw/sdk-review-input/typespec-review-context.json`.
8. For reviews whose package names all start with `Azure.ResourceManager.`,
   read the management review remediation skill identified by
   `remediationSkill.skillPath`. Use it as guidance for mapping generated .NET
   findings to C#-scoped `client.tsp` or SDK-repository guidance. Do not apply
   this management-plane guidance to other packages; map every finding in those
   reviews to `manual-investigation`.
9. Translate every SDK review finding exactly once. Do not create new findings.
   Prepare the TypeSpec remediation result with this shape:

```json
{
  "schemaVersion": 1,
  "status": "completed",
  "skillRevision": "<remediation skill commit SHA>",
  "source": {
    "specPrNumber": 123,
    "specHeadSha": "<spec commit SHA>"
  },
  "findings": [
    {
      "reviewIndex": 0,
      "findingIndex": 0,
      "remediation": {
        "target": "client.tsp|sdk-repository|duplicate|manual-investigation",
        "specSymbol": "Optional TypeSpec symbol",
        "suggestion": "Concrete remediation or investigation guidance",
        "confidence": "high|medium|low",
        "sourceLocation": {
          "file": "specification/.../changed-file.tsp",
          "line": 123
        }
      }
    }
  ]
}
```

Only include `sourceLocation` when the exact line was added or modified by this
PR in a changed TypeSpec file from the context. Otherwise omit it so a later
publisher cannot create a misleading inline comment. Use `client.tsp` for
C#-scoped API surface adjustments, `sdk-repository` when a spec author cannot
resolve the finding, `duplicate` only when the provided evidence proves another
signal already reported it, and `manual-investigation` when mapping or
remediation is uncertain. Do not propose a REST contract change to resolve a C#
SDK finding; use `manual-investigation` when a contract change would be required.

10. Call `publish_sdk_review` exactly once. Set `result` to the complete SDK
    review result as a JSON string and `remediation_result` to the complete
    TypeSpec remediation result as a JSON string.

The trusted safe-output job validates both structured results after threat
detection, restores canonical finding data, and generates both Markdown reports
deterministically.
