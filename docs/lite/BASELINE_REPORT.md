# PRISM-BASELINE-01 — Initial static audit

Date: 2026-12-15. Source: fork `main`, commit `b6cece3647ff7b716582ba987a7cd59bd06e17ed` (upstream v1.3.4). This is a **source inspection only**; it is **not** a Windows build or benchmark report.

## Repository verification
| Check | Status | Evidence |
| --- | --- | --- |
| Fork parent | PASS | `FortoGraphy/prism-download-manager` |
| Clean upstream mirror branch | PASS | Fork `main` at `b6cece3647ff`, same as inspected upstream |
| Isolated Lite integration branch | PASS | `lite` at `663d697a009a` |
| Isolated baseline task branch | PASS | `task/PRISM-BASELINE-01` created from `lite` |
| GitHub Actions execution by this task | NONE REQUESTED | No workflow manually invoked |
| GitHub Actions current repository state | UNKNOWN | Workflow state endpoint not available; settings must be checked by repo owner |
| GitHub Issues tracker | UNAVAILABLE | Fork returns HTTP 410: Issues disabled; use `docs/lite/ROADMAP.md` |

## Security and identity collision map
| Concern | Verified source | Current official value / behavior | Lite requirement |
| --- | --- | --- | --- |
| Tauri app identity | `app/src-tauri/tauri.conf.json` | `dev.prism.manager` | Different Lite identifier |
| Product/binary/installer | same config + `packaging/windows/` | `Prism`, `prism` and official installer hooks | Rename without overwriting official installation |
| Official updater | `app/src-tauri/tauri.conf.json`, `app/src-tauri/src/updates.rs` | Fetches signed `latest.json` from FortoGraphy releases | Disable official update checking/install in Lite |
| Update plugin startup | `app/src-tauri/src/main.rs` | Registers `tauri_plugin_updater` | Must be gated, not merely hide UI |
| App data | `crates/prism-core/src/paths.rs` | Windows `%APPDATA%\\Prism`, `prism.db`, `ipc.json` | Separate Lite directory/database/IPC |
| Native host data path | `crates/prism-native-host/src/paths.rs` | Same `%APPDATA%\\Prism` and IPC contract | Change app+host **together** |
| Browser native messaging host | `crates/prism-native-host/src/lib.rs`, `registration.rs` | `dev.prism.host`; per-user browser registry/manifest registration | New host/registry/manifest name |
| Extension protocol | `extension/src/background/native.ts`, `extension/src/shared/protocol.ts` | Extension calls named native host | Change in extension and host together |
| Chromium extension ID | `crates/prism-native-host/src/lib.rs`, `extension/keys/README.md` | `mmcdeiglkbfbicdjboocmhehodogilfl` | Generate distinct ID, validate origin policy |
| Firefox extension ID | `crates/prism-native-host/src/lib.rs` | `prism@prismdl.site` | Distinct ID |
| File associations | `app/src-tauri/tauri.conf.json` | `.torrent` associated with Prism | Remove for Lite |
| Native registration repair | `app/src-tauri/src/integration.rs`, `registration.rs` | Self-heals registrations | Must not override official host |
| Core startup | `app/src-tauri/src/main.rs` | `Core::start(CoreOptions::default())` | Gate unwanted services before normal operation |
| Native-host MCP | `crates/prism-native-host/src/main.rs` | Handles `Invocation::Mcp` | Compile-/command-gate in Lite |

### Workflow caveat
- `ci.yml` runs on push to `main` and on `pull_request` (including a PR into `lite`).
- `release.yml` runs on `v*` tags and manual dispatch, including potential publish.
- `pages.yml` has a schedule as well as `workflow_run`; `badge-refresh.yml` has a schedule. Their job guards restrict some behavior to upstream but the scheduled run itself may still exist.
- No PR, tag, release or push to `main` is authorized. Prefer disabling Actions in **fork Settings > Actions > General** until owner explicitly opts in. This setting was not modified by the assistant.

## Baseline test and measurement matrix
| Gate | Status | Reason |
| --- | --- | --- |
| Rust unit/integration suite | SKIPPED | No local Windows build environment executed |
| Cargo clippy whole workspace | SKIPPED | Not executed |
| UI build/typecheck/tests | SKIPPED | Not executed |
| Extension build/typecheck/tests | SKIPPED | Not executed |
| Native host/browser E2E | SKIPPED | Not executed |
| Windows NSIS/MSI/portable build | SKIPPED | Not executed |
| Download/resume/video/capture real tests | SKIPPED | Windows device/browser not under test |
| Installer size, idle RAM/CPU, startup | NOT MEASURED | Needs reproducible Windows measurement |

## Next actions
1. Review Windows toolchain requirements from upstream `BUILD.md`; use an isolated VM or Windows test account to prevent the unmodified upstream installer from colliding with an existing Prism installation.
2. Run `scripts/lite/test-baseline.ps1 -InstallDependencies` locally. Include `-IncludeExtensionE2E` only once browser E2E prerequisites are present.
3. Build unmodified Windows setup + portable locally, no GitHub Actions, and record exact commands and log paths.
4. Measure baseline performance and download correctness with a controlled workload.
5. Only after baseline tests PASS: begin `PRISM-LITE-CORE-02` and identity isolation.

**Disposition:** STATIC SOURCE AUDIT COMPLETE; BASELINE NOT YET ACCEPTED. No feature removal, app identity edits, merge, workflow run or release performed.
