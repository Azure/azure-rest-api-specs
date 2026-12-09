## Eval Results

> Timestamp: 2026-12-08T08:42:36.412Z

Routing and minimal capability coverage for azure-typespec-assessment.

| Stimulus | Environment | Skills | Graders | Pass Rate | Duration | Tokens | Turns | Tool Calls | Verdict |
|---|---|---|---|---|---|---|---|---|---|
| a01-remove-property-add-different-property | <details><summary>7 files · 1 command · 1 env var</summary>Files: `fixtures/001001-property-change/setup.js` → `eval-fixture/setup.js`, `fixtures/001001-property-change/.gitignore` → `eval-fixture/.gitignore`, `fixtures/001001-property-change/package.json` → `eval-fixture/package.json`, `fixtures/001001-property-change/pnpm-lock.yaml` → `eval-fixture/pnpm-lock.yaml`, `fixtures/001001-property-change/pnpm-workspace.yaml` → `eval-fixture/pnpm-workspace.yaml`, `fixtures/001001-property-change/base` → `eval-fixture/base`, `fixtures/001001-property-change/head` → `eval-fixture/head`<br/>Commands: `node eval-fixture/setup.js --baseline-message "Widget fixture baseline for property compatibility" --head-message "Remove employee age and add city" --label "property-change fixture"`<br/>Env: `PNPM_CONFIG_REGISTRY`</details> | `azure-typespec-assessment` | ✅ skill-invocation requires azure-typespe… 1/1<br>✅ file-exists assessment-work/ass… 1/1<br>✅ prompt "Check the generated…" 1/1 | 1/1 | 4m 28s | 1,119,174 | 19 | <details><summary>37 calls</summary>view: 16, powershell: 13, web_fetch: 4, skill: 1, apply_patch: 1, read_powershell: 1, stop_powershell: 1</details> | ✅ |

> Model: gpt-6.1-terra | Judge: gpt-6.1-terra | Executor: copilot-sdk
