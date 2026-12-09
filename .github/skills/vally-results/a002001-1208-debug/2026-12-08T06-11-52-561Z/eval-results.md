## Eval Results

> Timestamp: 2026-12-08T06:16:34.397Z

Assessment coverage for misuse of OpenAPI.extension in TypeSpec source.

#### ⚠️ Warnings

- `[backend-cleanup-failed] Backend cleanup failed during cleanup of finalized attempt after placement: EBUSY: resource busy or locked, rmdir 'C:\Users\V-XINN~1\AppData\Local\Temp\vally-eval-Y19gRE'` at D:\Azure\azure-rest-api-specs\.github\skills\azure-typespec-assessment\evals\002001.eval.yaml

| Stimulus | Environment | Skills | Graders | Pass Rate | Duration | Tokens | Turns | Tool Calls | Verdict |
|---|---|---|---|---|---|---|---|---|---|
| a04-openapi-extension-decorator-misuse | <details><summary>7 files · 1 command · 1 env var</summary>Files: `fixtures/_shared/setup.js` → `eval-fixture/setup.js`, `fixtures/_shared/.gitignore` → `eval-fixture/.gitignore`, `fixtures/_shared/package.json` → `eval-fixture/package.json`, `fixtures/_shared/pnpm-lock.yaml` → `eval-fixture/pnpm-lock.yaml`, `fixtures/_shared/pnpm-workspace.yaml` → `eval-fixture/pnpm-workspace.yaml`, `fixtures/002001-openapi-extension-misuse/base` → `eval-fixture/base`, `fixtures/002001-openapi-extension-misuse/head` → `eval-fixture/head`<br/>Commands: `node eval-fixture/setup.js --baseline-message "Widget fixture baseline for OpenAPI extension misuse" --head-message "Add OpenAPI.extension decorator to EmployeeProperties" --label "openapi-extension fixture"`<br/>Env: `PNPM_CONFIG_REGISTRY`</details> | `azure-typespec-assessment` | ✅ skill-invocation requires azure-typespe… 1/1<br>✅ file-exists assessment-work/ass… 1/1<br>✅ run-command node -e "const n='r… 1/1<br>✅ run-command node -e "const n='d… #1 1/1<br>✅ run-command node -e "const n='c… 1/1<br>✅ run-command node -e "const n='d… #2 1/1<br>✅ prompt "Check the assessmen…" 1/1 | 1/1 | 3m 28s | 719,827 | 16 | <details><summary>32 calls</summary>view: 16, powershell: 7, web_fetch: 4, apply_patch: 2, skill: 1, read_powershell: 1, stop_powershell: 1</details> | ✅ |

> Model: gpt-6.1-terra | Judge: gpt-6.1-terra | Executor: copilot-sdk
