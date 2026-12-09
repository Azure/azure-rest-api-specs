## Eval Results

> Timestamp: 2026-12-08T05:56:26.833Z

Routing and minimal capability coverage for azure-typespec-assessment.

#### ⚠️ Warnings

- `[backend-cleanup-failed] Backend cleanup failed during cleanup of finalized attempt after placement: EBUSY: resource busy or locked, rmdir 'C:\Users\V-XINN~1\AppData\Local\Temp\vally-eval-Q7KPMC'` at D:\Azure\azure-rest-api-specs\.github\skills\azure-typespec-assessment\evals\001001.eval.yaml

| Stimulus | Environment | Skills | Graders | Pass Rate | Duration | Tokens | Turns | Tool Calls | Verdict |
|---|---|---|---|---|---|---|---|---|---|
| a01-remove-property-add-different-property | <details><summary>7 files · 1 command · 1 env var</summary>Files: `fixtures/_shared/setup.js` → `eval-fixture/setup.js`, `fixtures/_shared/.gitignore` → `eval-fixture/.gitignore`, `fixtures/_shared/package.json` → `eval-fixture/package.json`, `fixtures/_shared/pnpm-lock.yaml` → `eval-fixture/pnpm-lock.yaml`, `fixtures/_shared/pnpm-workspace.yaml` → `eval-fixture/pnpm-workspace.yaml`, `fixtures/001001-property-change/base` → `eval-fixture/base`, `fixtures/001001-property-change/head` → `eval-fixture/head`<br/>Commands: `node eval-fixture/setup.js --baseline-message "Widget fixture baseline for property compatibility" --head-message "Remove employee age and add city" --label "property-change fixture"`<br/>Env: `PNPM_CONFIG_REGISTRY`</details> | `azure-typespec-assessment` | ✅ skill-invocation requires azure-typespe… 1/1<br>✅ file-exists assessment-work/ass… 1/1<br>✅ prompt "Check the generated…" 1/1 | 1/1 | 3m 05s | 879,268 | 16 | <details><summary>36 calls</summary>view: 17, powershell: 11, web_fetch: 4, skill: 1, apply_patch: 1, read_powershell: 1, stop_powershell: 1</details> | ✅ |

> Model: gpt-6.1-terra | Judge: gpt-6.1-terra | Executor: copilot-sdk
