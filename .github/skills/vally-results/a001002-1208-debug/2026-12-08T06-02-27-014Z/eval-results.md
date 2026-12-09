## Eval Results

> Timestamp: 2026-12-08T06:06:02.773Z

Assessment of a manual ARM action operation replacing a resource action template.

#### ⚠️ Warnings

- `[backend-cleanup-failed] Backend cleanup failed during cleanup of finalized attempt after placement: EBUSY: resource busy or locked, rmdir 'C:\Users\V-XINN~1\AppData\Local\Temp\vally-eval-LoNGK2'` at D:\Azure\azure-rest-api-specs\.github\skills\azure-typespec-assessment\evals\001002.eval.yaml

| Stimulus | Environment | Skills | Graders | Pass Rate | Duration | Tokens | Turns | Tool Calls | Verdict |
|---|---|---|---|---|---|---|---|---|---|
| a02-arm-action-route-template-replacement | <details><summary>7 files · 1 command · 1 env var</summary>Files: `fixtures/_shared/setup.js` → `eval-fixture/setup.js`, `fixtures/_shared/.gitignore` → `eval-fixture/.gitignore`, `fixtures/_shared/package.json` → `eval-fixture/package.json`, `fixtures/_shared/pnpm-lock.yaml` → `eval-fixture/pnpm-lock.yaml`, `fixtures/_shared/pnpm-workspace.yaml` → `eval-fixture/pnpm-workspace.yaml`, `fixtures/001002-action-route-change/base` → `eval-fixture/base`, `fixtures/001002-action-route-change/head` → `eval-fixture/head`<br/>Commands: `node eval-fixture/setup.js --baseline-message "Widget fixture baseline for action route" --head-message "Change Widget action route" --label "action-route fixture"`<br/>Env: `PNPM_CONFIG_REGISTRY`</details> | `azure-typespec-assessment` | ✅ skill-invocation requires azure-typespe… 1/1<br>✅ file-exists assessment-work/ass… 1/1<br>✅ prompt "Check the assessmen…" 1/1 | 1/1 | 2m 38s | 582,464 | 13 | <details><summary>24 calls</summary>view: 10, powershell: 6, web_fetch: 4, skill: 1, apply_patch: 1, read_powershell: 1, stop_powershell: 1</details> | ✅ |

> Model: gpt-6.1-terra | Judge: gpt-6.1-terra | Executor: copilot-sdk
