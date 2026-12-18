# Migration Report: Prism Lite v1.4.0

## 1. Baseline & Rollback SHAs

- **Pre-merge `lite` HEAD (rollback point)**: `9124a6d8eeeeb52c66e657b7534b5e6b7ab83faa`
- **Upstream `v1.4.0` tag**: `600bec452ab8ffa7451dbaa3591c755e7e8cf11e`
- **Fork `main` HEAD**: `b777627a63048dea9d0d73058511603699df85a8` (contains unreleased post-1.4.0 commits; excluded from `lite`)

Rollback command if needed:
```powershell
git reset --hard 9124a6d8eeeeb52c66e657b7534b5e6b7ab83faa
```
Or revert the merge commit on `lite` with `git revert -m 1 <merge-commit-sha>`.

## 2. Merge & Conflict Summary

- Merged `600bec452ab8ffa7451dbaa3591c755e7e8cf11e` (`v1.4.0`) into `lite` via `git merge --no-ff`.
- **Conflicts**: None (0 merge conflicts; `updates.rs` and `settings.rs` auto-merged cleanly).
- Post-merge adjustments applied to `crates/prism-core/src/settings.rs` to wire v1.4.0's new `lightweight: true`, `onboarding_done: true`, and `announcements.enabled: false` defaults, plus unit tests.

## 3. Feature Mapping (Lite 1.4.0)

- **Core retained**: HTTP/HTTPS, FTP, segmented download, pause/resume, browser capture, video download, torrent/magnet, queue/scheduler.
- **Lightweight Mode**: Enabled by default (`appearance.lightweight = true`, `density = Compact`, `motion = Reduced`, `reduce_transparency = true`, `window_material = false`).
- **Setup Guide / Announcements / Check Updates**: `onboarding_done = true`, `announcements.enabled = false`, `general.check_updates = false`.
- **Auto Extract / Open on Finish / MCP**: Upstream v1.4.0 defaults are already `false` (`archives.auto_extract`, `downloads.open_when_finished`, `automation.enabled`).
- **Prism Send / Hugging Face / Site Grabber / Standalone Media Tools**: Hidden from default toolbar/sidebar via `hidden_tools: ["grabber", "model"]` and `hidden_sidebar: ["tools", "grabber"]`.
- **Upstream binary updater**: Disabled at runtime in `app/src-tauri/src/updates.rs`.

## 4. Extension Compatibility & Coexistence

- Uses the official upstream Chrome extension (`extension/`) and native messaging protocol (`crates/prism-native-host/`) without modification.
- **Coexistence limit**: Official Prism and Prism Lite share the same `dev.prism.manager` app identifier and native messaging host registration. Do not run both simultaneously on the same machine.

## 5. OTA Update Research (Windows Portable)

- Upstream `app/src-tauri/src/updates.rs` uses `tauri-plugin-updater` against `FortoGraphy/prism-download-manager` releases and explicitly returns `can_self_update() == false` when `portable.txt` is present.
- For a future Lite fork OTA on Windows Portable:
  1. Host a signed `latest.json` (or custom manifest) on `blamag999/prism-download-manager` Releases with an independent signing key.
  2. Verify version semver, cryptographic signature, and SHA-256 checksum before extracting.
  3. Preserve `portable.txt` and user data directory, stage the new binary, and keep a `.bak` executable for rollback on launch failure.
- Until an independently signed fork channel is established, the updater remains disabled in `v1.4.0-lite.1`.
