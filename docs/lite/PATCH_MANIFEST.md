# Prism Lite Patch Manifest (vs upstream v1.4.0)

Upstream baseline: `v1.4.0` (`600bec452ab8ffa7451dbaa3591c755e7e8cf11e`).
Target version: `v1.4.0-lite.1`.

## Code Patches (3 files)

| File | Symbols / Scope | Kind | Purpose | Sync Risk |
|---|---|---|---|---|
| `app/src-tauri/src/updates.rs` | `upstream_updates_enabled()`, `can_self_update()`, `check_update()` | Runtime-disabled | Disables upstream binary self-update checks and installation (`upstream_updates_enabled() -> false`). | Low |
| `crates/prism-core/src/settings.rs` | `Settings::default()`, `AnnouncementSettings::default()`, `General::default()`, `Appearance::default()`, `tests::*` | Disabled-by-default / UI-hidden-by-default | Sets `onboarding_done: true`, `announcements.enabled: false`, `general.check_updates: false`, `appearance.lightweight: true`, `density: Compact`, `motion: Reduced`, `reduce_transparency: true`, `window_material: false`, `hidden_tools: ["grabber", "model"]`, `hidden_sidebar: ["tools", "grabber"]`. Upstream defaults already keep `automation.enabled: false` (MCP), `archives.auto_extract: false`, `downloads.open_when_finished: false`. | Low |
| `crates/prism-video/src/tools.rs` | `tests` (`BtbN/FFmpeg-Builds` `latest_tag`) | Test fix | Falls back to `"latest"` when GitHub API redirect has no tag in test. | Low |

## Isolation Classification

- **Retained**: HTTP/HTTPS, FTP, segmented downloads, pause/resume, browser capture, video download, torrent/magnet, queue/scheduler, checksums, antivirus scan.
- **Runtime-disabled**: Upstream binary updater (`app/src-tauri/src/updates.rs`).
- **Disabled-by-default (settings)**: `check_updates`, `announcements.enabled`, `onboarding_done: true` (setup guide does not auto-show), `archives.auto_extract`, `downloads.open_when_finished`, `automation.enabled` (MCP).
- **UI-hidden-by-default (`hidden_tools` / `hidden_sidebar`)**: Site Grabber (`grabber`), Hugging Face (`model`), Tools sidebar section (`tools`: Prism Send, Standalone Media Tools, Hugging Face). Prism Send only listens while its window is open, so hiding it prevents background listening.
- **Excluded from build**: None (`exclude_from_lite_build: []`).

## Lite-Only Files (non-upstream)

- `AGENTS.md`, `profiles/lite.json`
- `.github/workflows/prism-lite-portable.yml` (manual `workflow_dispatch` Windows x64 Portable build)
- `docs/lite/*`
- `scripts/lite/check-upstream.ps1`, `scripts/lite/test-baseline.ps1`
