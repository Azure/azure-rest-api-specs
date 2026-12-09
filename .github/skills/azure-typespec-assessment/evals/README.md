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

From `.github\skills`, run:

```powershell
vally lint azure-typespec-assessment --strict
vally eval -e azure-typespec-assessment\evals\assessment.eval.yaml `
  --skill-dir . --workers 1 --max-retries 0 `
  --output jsonl --output-dir <output-directory>
```

The fixture-based capability evals (`001001`, `001002`, `002001`, and `005001`)
use Vally's local skill discovery instead of copying the skill directory.
Run them from `.github\skills` with `--skill-dir .`, for example:

```powershell
vally eval -e azure-typespec-assessment\evals\001001.eval.yaml `
  --skill-dir . --workers 1 --max-retries 0 `
  --output jsonl --output-dir <output-directory>
```

This makes the original discovered skills available to the local executor and
avoids copying installed dependencies inside fixture directories. It does not
isolate the skill source, and Docker staging may still copy it. Use the eval's
configured timeout rather than the 120-second routing-check timeout.

Fixture root files are centralized in
`azure-typespec-assessment\evals\fixtures\_shared\`:
`setup.js`, `.gitignore`, `package.json`, `pnpm-lock.yaml`, and
`pnpm-workspace.yaml`. Individual fixture folders keep only `base/` and `head/`
content for each test scenario.
