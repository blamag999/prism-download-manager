# Prism Lite architecture (approved design; not yet implemented)

Baseline: upstream Prism v1.3.4, fork at `b6cece3647ff7b716582ba987a7cd59bd06e17ed` (2026-12-15 review).

## Objective
One upstream-compatible codebase; `main` tracks the official project, `lite` carries minimal, isolated changes. Primary target: Windows 10/11 x64.

## Preserve
- `crates/prism-engine`: HTTP(S), FTP/FTPS, parallel segments, retry, resume and integrity.
- `crates/prism-core`: persistence (SQLite), queues, scheduler, categories, settings and browser IPC.
- `crates/prism-video`: yt-dlp/FFmpeg, HLS/DASH and supported media downloads.
- `crates/prism-native-host` and `extension/`: browser capture / media capture.
- `app/src-tauri` / `app/src`: Tauri desktop app and React UI.

## Remove from Lite builds after dependency audit
- BitTorrent / magnet (librqbit, `prism-torrent`), Hugging Face models, MCP/agent server, site grabber and extra media conversion/ZIP utilities.
- Prefer Cargo feature gating and compile-time conditional modules; do not physically delete upstream code.
- Ensure feature gating works across dependency tree, Rust manager, Tauri command registration, menus, routes, extension handlers, installer integrations and tests. Do not leave broken commands or background services.
- `profiles/lite.json` is an **intent/acceptance specification only**. It does NOT toggle features until implementation provides a validated binding.

## UI target
A compact downloader: add URL, resume/pause, stop, delete, settings; all/active/completed/queues/categories; name, size, progress, speed, ETA and state. Keep Vietnamese/English and dark/light; reduce visual effects, not readability or accessibility. Preserve mini window as optional; disable drop zone by default.

## Packaging and identity isolation
- Replace `dev.prism.manager` with a fork-specific identifier.
- Replace native-messaging host `dev.prism.host` consistently in app, manifests, scripts and browser integration.
- Use separate database/settings/cache directories and independent installer product/registry names.
- Do not reuse the official Chrome Web Store extension ID; validate custom-extension registration/permissions and local testing.
- Disable the official in-app update endpoint and key on Lite; only implement updates later with a separate trusted signing chain.
- Remove torrent/magnet associations from Lite installer.
- Keep source attribution and license notices.

## Quantitative goals (targets, not verified improvements)
- Idle RAM: aim >=15% less than clean baseline, with equal reliability.
- Windows installer size: aim 10–20% reduction where feasible.
- Startup: no regression; HTTP/video performance: no material regression.
- Measure on same Windows hardware, same browser, same sample workload.

## Compatibility gates
- Download known test files: single stream, ranged/multi-segment, redirects, 401/403, rate limiting, mirrors and interruption/resume.
- Browser extension captures regular download and video; fail-open to browser if app unavailable.
- SQLite migration safe, queues/schedules/limits work, no duplicate handling by two extensions.
- Full build unchanged by Lite gating; Lite cannot accidentally launch disabled-feature routes or IPC.
