# Prism Lite — Minimal Patch (owner-approved scope revision)

This decision supersedes conflicting compile-time exclusion, dependency removal, mandatory identity redesign and footprint targets in earlier Lite planning documents.

## Priority
Upstream compatibility and low maintenance first; moderate UI and functional customization second. Keep original Rust dependencies, database schema, download engine, browser protocol and build architecture. No crate removal or broad refactor.

## Scope
- Reuse existing appearance.hiddenSidebar and other upstream settings wherever possible.
- Hide torrent/magnet, Hugging Face models, site grabber and standalone media tools from normal UI. Preserve video downloading and FFmpeg remux.
- Disable MCP/agent control using existing settings if supported; otherwise use the smallest audited runtime gate. Preserve browser IPC and native host security.
- Prevent automatic torrent session startup in the Lite configuration where needed; preserve existing saved jobs and data. Do not silently delete or modify them.
- Audit entry points (menus, routes, clipboard, browser capture, file associations) and distinguish hidden features from disabled features. Do not claim compile-time exclusion.
- Keep optional features recoverable where practical. Avoid changes to extension identity/protocol unless necessary.
- Simplify existing UI using settings and small CSS/component changes, not a redesign.
- Disable upstream binary self-update for customized builds; source updates via Git. Do not install alongside official Prism unless identity isolation is validated; separate identity is optional if user chooses coexistence.
- No fixed RAM or binary-size reduction target. Measure actual effects if practical.

## Workflow
Keep main as pristine upstream mirror; lite carries minimal patches. Review incoming upstream changes and reapply/merge small isolated commits. No automatic Actions, release, tag or merge. Owner reports repository Actions disabled.

## Acceptance
Run relevant local tests and Windows build; verify HTTP downloads, resume, video and browser capture. Check hidden routes and disabled background features. Record changed files, rationale, actual tests and conflicts. No claims of runtime validation without evidence.

Baseline local validation remains pending. Earlier compile-time stripping tasks are superseded, not authorized for implementation.
