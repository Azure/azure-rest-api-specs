# Azure TypeSpec assessment eval

`assessment.eval.yaml` contains four routing checks and one hermetic capability
check:

- two prompts that must invoke `azure-typespec-assessment`;
- one authoring prompt that must invoke `azure-typespec-author`;
- one SDK generation prompt that must invoke
  `azsdk-common-generate-sdk-locally`;
- one no-changes assessment that invokes the production coordinator against a
  temporary Git repository and verifies its command, files, structured status,
  workflow state, and response.

The eval intentionally contains no assessment replay data, benchmark fixtures,
or custom eval scripts.

From the repository root, install dependencies and set
`ASSESSMENT_EVAL_YAML_DIR` to the absolute path of the assessment skill's installed
`yaml` package. The capability check uses this path to link the package into its
temporary repository.

```powershell
pnpm install
$env:ASSESSMENT_EVAL_YAML_DIR = (Resolve-Path .github\skills\azure-typespec-assessment\node_modules\yaml).Path
Set-Location .github\skills
```

Then run the eval commands in the same PowerShell session so they inherit the
environment variable:

```powershell
vally lint azure-typespec-assessment --strict
vally eval -e azure-typespec-assessment\evals\assessment.eval.yaml `
  --workers 1 --max-retries 0 `
  --output jsonl --output-dir <output-directory>
```

Case evals such as `001001.eval.yaml` can map the shared `.generated/workspace-inputs`
snapshot to `eval-fixture/workspace-inputs` while keeping their own base and head fixtures.
The pipeline generates the snapshot before running the evals. To generate it locally,
run this from the repository root after installing dependencies:

```powershell
node .github\skills\azure-typespec-assessment\evals\pipeline\stage-workspace-inputs.ts
```
