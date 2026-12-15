# Prism Lite identity and update isolation gate

Goal: Lite and official Prism must coexist without interfering with one another. All changes are **future work**, not yet applied.

## Required before first Lite installer
- [ ] Tauri `identifier`, product name, binary name, window titles, installer naming and update UI are Lite-specific.
- [ ] Windows per-user data dir is `%APPDATA%\\PrismLite` (or another explicitly chosen isolated path); companion native host uses exactly the same path selection and IPC protocol.
- [ ] Existing Prism `%APPDATA%\\Prism` settings, SQLite DB, downloads and logs are not modified.
- [ ] Native host name and manifests are Lite-specific; installer registry registration does not overwrite `dev.prism.host`.
- [ ] Chromium and Firefox extension IDs differ from official Prism; validate allowed origin/extension IDs in host registration.
- [ ] Do not reuse `extension/keys/prism-dev.pem` to identify Lite. Any build-time key-generation process must not alter upstream's identity in `main`.
- [ ] Remove torrent file association and magnet handler from Lite Windows packaging and runtime argument parsing.
- [ ] Official update endpoint and official signing key are not used by Lite. Disable update check/install commands until an independent update channel and signing key are defined.
- [ ] Autostart, single-instance mutex, process launch name, tray menu, default downloads folder and uninstall cleanup cannot target official Prism assets.
- [ ] Native messaging repair/uninstall only edits Lite-specific registry and manifest entries.
- [ ] Program startup and uninstall are tested with official Prism installed side-by-side.
- [ ] License (MIT), attribution and third-party notices remain intact.

## Test scenarios
1. Install official Prism, create queued and interrupted downloads, verify database exists.
2. Launch Lite in a separate installation, connect only Lite extension and send test capture.
3. Restart official Prism; verify official extension/host still works and both programs have separate `ipc.json`.
4. Uninstall Lite; verify official app, registry entries, extension, DB and downloads remain.
5. Confirm Lite does not query or apply updates from upstream signed release channel.

**Security rule:** never enable a fork updater by pointing it at original signed binaries with copied keys; independent updates require separate signing and endpoint.
