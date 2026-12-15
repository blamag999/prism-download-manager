# Prism Lite implementation roadmap

Owner-approved scope as of 2026-12-15. Current state: **R0 structure / planning only, not built or benchmarked**.

| ID | Deliverable | Exit gate |
| --- | --- | --- |
| PRISM-BASELINE-01 | Verify fork/upstream history, document security/identity touchpoints, perform unmodified Windows local build/tests, record RAM, CPU, binary size and startup | Evidence and baseline report, all required tests pass |
| PRISM-LITE-CORE-02 | Isolate optional modules (torrent, HF models, MCP, grabber, media tools) via compile-time/runtime gates | Lite excludes unused handlers/deps; Full remains functional; core regression pass |
| PRISM-LITE-UI-03 | Minimal toolbar, sidebar, settings, translated UI; no dead routes | Navigation, persistence and accessibility tests pass |
| PRISM-LITE-PERF-04 | Remove unnecessary background startup and heavy effects; benchmark like-for-like | No throughput/CPU/startup regression; measured size/RAM |
| PRISM-LITE-SYNC-05 | Upstream diff checker, controlled update branch, documented conflict/rollback process | Test synchronization on a temporary branch; no auto-merge |
| PRISM-LITE-QA-06 | Windows portable + installer validation, extension/host, recovery, security and license audit | All mandatory tests pass locally; release remains gated |

## Execution rules
- Keep `main` identical to upstream; all project files belong in `lite`.
- Work on one task branch at a time. Do not advance to the next gate on FAIL.
- No GitHub Actions, automatic PR execution, tag/release or merge without explicit authorization.
- Each phase must report actual commit SHA, PASS/FAIL/SKIPPED tests and measurable artifacts.
- Baseline is the first implementation gate; no claims of performance improvements until measured.
- Suggested eventual version: `1.3.4-lite.1`, but **do not create tags/releases yet**.

## First technical audit targets
1. Rust dependency graph (`cargo tree`) and feature coupling from `prism-core` to `prism-torrent`.
2. `app/src-tauri/tauri.conf.json`, `updates.rs`, `integration.rs`, `packaged.rs`.
3. Browser manifests, native-host registration and Chrome extension ID.
4. Database directory and schema migration behavior.
5. Windows installer hooks, file associations, registry entries.
6. Full baseline build/test matrix as described in upstream BUILD.md.
