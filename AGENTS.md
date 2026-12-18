# Prism Lite — repository working rules

Scope: maintain a lean Windows 10/11 x64 download manager based on the upstream Prism project.

## Branches and source of truth
- `main` is the untouched upstream mirror. Never put Lite-specific code or documentation on `main`.
- `lite` is the integration branch for the custom edition.
- Develop directly on `lite` as explicitly approved by the owner. Do not create auxiliary branches or release without owner approval.
- Upstream: https://github.com/FortoGraphy/prism-download-manager (branch `main`).
- Keep the MIT LICENSE, existing copyright notices and THIRD_PARTY.md obligations.

## Required engineering behavior
1. Read this file, BUILD.md, ARCHITECTURE.md, docs/lite/ARCHITECTURE.md, docs/lite/FEATURE_MATRIX.md, and docs/lite/UPSTREAM_SYNC.md before editing.
2. Prefer additive configuration / feature flags over deleting or renaming upstream files.
3. Keep `prism-engine`, segmented downloads, resume/checkpoint integrity, browser capture, video, and data migrations working.
4. Defer destructive changes to `prism-torrent`, Hugging Face, MCP, grabber and media tools until callers, dependencies and tests are mapped. Removing a UI button alone does not remove runtime code.
5. Do not collide with official Prism's app identifier, data path, native host name, extension identity, installer registration or updater. Keep the official updater disabled for Lite until an independently signed Lite update channel exists.
6. Never automatically execute GitHub Actions, create release tags, publish releases, enable auto-merge, change repository defaults, or merge PRs. Existing workflows may trigger on `main` pushes or PRs: check triggers before any push/PR.
7. Execute relevant tests and builds locally; report PASS/FAIL/SKIPPED with logs, exact commands and the tested commit SHA. Do not claim success without executing.
8. Record all completed work in this repository, documenting changes and rollback. Unvalidated or partial work may stay on `lite` with explicit status and rollback SHA, but must not be released.
9. Do not download/install or execute unknown updater binaries automatically. Preserve provenance and checksum checks for trusted third-party tools.
10. Optimize token usage and build resources. Use incremental builds and narrow tests first, followed by complete regression gates before proposing integration.

## Delivery gates
- Baseline: inspect clean upstream fork, run full local test suite and build unmodified portable/installer; capture executable size, RAM idle, CPU idle, startup and download tests.
- Lite implementation: feature isolation on Rust + Tauri + frontend with tests for disabled-feature routes/IPC, settings and browser messaging.
- Security: independently identify and disable original app's updater and other identifiers; verify original Prism and Lite can coexist without sharing user data.
- Upstream sync: report incoming commits and local conflicts; integrate only on explicit owner request.
- Release: only on an explicit future owner request, once local acceptance tests pass.

See docs/lite/ROADMAP.md for task IDs and acceptance criteria.
