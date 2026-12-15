# Optional module isolation — static audit

Baseline b6cece3647ff7b716582ba987a7cd59bd06e17ed. No production code changed; no build executed.

## Findings and implementation order

1. Torrent is a direct unconditional dependency in both core and Tauri Cargo manifests. Core manager/mod.rs owns a lazy OnceCell engine and restores saved jobs; manager/jobs.rs has Job::Torrent, progress, stop, details and spawn dispatch. Model ItemKind::Torrent is persisted. Preserve serialized enum and DB schema; reject unsupported jobs safely in Lite without deleting files. Gate actual engine, imports, methods and commands; do not simply remove the workspace member. Build Lite by package, not entire workspace (workspace includes torrent).
2. Tauri commands.rs exposes inspect/read/add/select torrent APIs; main.rs registers them and accepts magnet and torrent CLI targets. App.tsx has lazy torrent routes. Audit clipboard, capture, menus, settings, IPC, details and extension before enabling Lite. Windows installer-hooks.nsh writes magnet and Prism.Magnet registry entries; Lite installer must neither write nor remove official registrations.
3. Hugging Face is coupled to ordinary HTTP jobs via huggingface::authorize in manager/jobs.rs, model queue and completion handling in main.rs. Gate dedicated model APIs and token injection; preserve ordinary public HTTP downloads. Do not remove generic HTTP authentication or cookies.
4. MCP is exposed through native-host args.rs Invocation::Mcp and main.rs; native-host lib.rs gates MCP under host, not a separate feature. Split MCP from browser host, audit control/CLI and core IPC authorization; preserve native browser messaging and caller allowlist. Sidecar build script must propagate the edition consistently.
5. Grabber shares core manager state, bootstrap payload and database. Gate crawling and commands while retaining compatible serialized fields/schema. Sidebar already has hiddenSidebar settings, useful for UI but not backend isolation.
6. Media extras share FFmpeg with required video downloads. Gate only standalone conversion/compression and archive extras after call graph inspection. Preserve remux, HLS/DASH and video tool integrity checks.

## Required implementation sequence
- Baseline local tests first.
- Identity isolation before running a modified installer or extension.
- Introduce explicit edition flags with default Full behavior unchanged. Verify Cargo feature unification across app/core/native host. Ensure no default feature re-enables torrent in Lite.
- Gate Torrent end-to-end first, then MCP, HF, Grabber and media extras independently.
- Compare cargo tree for targeted Lite app and sidecar; check librqbit absent from Lite dependency graph. Full workspace tests alone do not prove Lite exclusion.
- Keep existing schema and wire compatibility; return clear unsupported-feature errors; no silent data deletion.
- Test both editions, then browser E2E and Windows packaging. Record measured results.

## Status
Static map only, not exhaustive. All implementation and runtime validation remain pending. No Actions, merge, tag or release.
