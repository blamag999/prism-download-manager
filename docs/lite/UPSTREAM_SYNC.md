# Upstream synchronization policy

**No unattended merge, push, workflow execution or release.** `main` is the upstream mirror; `lite` is custom.

## Remotes
- `origin`: https://github.com/blamag999/prism-download-manager.git
- `upstream`: https://github.com/FortoGraphy/prism-download-manager.git

## Safe inspection (no push/merge)
Run `scripts/lite/check-upstream.ps1` locally. It fetches upstream refs and reports ahead/behind, incoming commits and diff stats. It never modifies the checked-out branch, pushes or opens PRs.

## Controlled integration (manual only)
1. Ensure the tree is clean and record the current `lite` commit SHA for rollback; do not create a backup branch.
2. Review upstream commit range, especially changes in app ID, updater, native host, extension, Rust core, DB migrations, dependencies, workflows and installer scripts.
3. When explicit permission is granted and workflows are safe, fast-forward fork `main` to upstream `main`; note: **pushing `main` triggers upstream CI by default**, so do not do it while Actions are enabled unless approved.
4. Merge the approved stable upstream tag directly into `lite` after checking workflow triggers. Resolve conflicts while retaining Lite features and identity.
5. Run targeted tests, complete local tests, extension E2E and Windows release build. Compare size/RAM/startup/download results.
6. Record SHA, upstream version, conflict resolution, test results and rollback. Keep unvalidated commits unreleased.
7. Never integrate unattended and never push a release tag automatically.

Note: creating a PR targeting `lite` can still trigger upstream `pull_request` workflows. Inspect/disable workflow triggers or get permission before opening a PR.

Use `git rerere` locally if desired to learn recurring conflict resolutions, but review each reuse.
