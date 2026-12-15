# PRISM-BASELINE-01 — Local validation — FAIL

## Earlier static audit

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

## Local validation on 2026-12-15

**FAIL. Keep PRISM-BASELINE-01 open.** Tested branch `task/PRISM-BASELINE-01` at
`7354ffdeecd4aa0babe26f4396e4b73a2c9748cc` with local harness changes below.
The diff from the upstream mirror to that SHA contains only Lite documents, scripts,
AGENTS.md and the intent profile. Production code, download engine and lockfiles are unchanged.

The isolated cloud machine runs Debian 13 x86_64 with 4 CPUs and 32 GiB RAM.
Node 24.22.3, npm 11.19.1, Rust 1.100.1, Clippy 0.1.100, PowerShell 7.4.19,
WebKitGTK 2.52.6 and Chromium 156.0.8078.79 were available after setup.
Visual Studio Build Tools, MSVC and Windows SDK tools were unavailable.
The Windows target requires a separate Windows 10/11 x64 test account or VM.

### Local commands and results

Run from the repository root after installing the dependencies in BUILD.md.
The cloud setup extracted Debian development packages into a private prefix.
The raw logs below are temporary files on this instance. The table records their results.

```bash
export HOME=/workspace/.prism-test
export PATH="$HOME/.cargo/bin:/tmp/ps/opt/microsoft/powershell/7:$PATH"
export CARGO_BUILD_JOBS=4 CARGO_PROFILE_DEV_DEBUG=0 npm_config_fetch_retries=1
export LIBRARY_PATH="$HOME/sys/usr/lib/x86_64-linux-gnu"
export LD_LIBRARY_PATH="$LIBRARY_PATH"
export PKG_CONFIG_PATH="$LIBRARY_PATH/pkgconfig:$HOME/sys/usr/share/pkgconfig"
export PRISM_E2E_CHROME_PATH=/usr/bin/chromium
pwsh -NoProfile -File scripts/lite/test-baseline.ps1 -InstallDependencies -IncludeExtensionE2E -BuildWindows >/tmp/baseline.log 2>&1
```

| Gate | Result | Observations |
| --- | --- | --- |
| UI | PASS | npm ci, build, typecheck, 138 tests in 19 files |
| Extension | PASS | npm ci, Chromium and Firefox builds, typecheck, 74 tests in 10 files |
| Vite UI demo | PASS | Headless Chromium rendered All downloads with 22 items on port 1420 |
| Rust outside prism-app | PASS | 490 passed, 0 failed, 14 ignored. Same counts in the initial run and script, counted once |
| Debug native host | PASS | Built from the locked workspace and copied to Tauri's target-specific sidecar location |
| Desktop Rust tests | PASS | 17 passed in prism-app on Linux |
| Clippy | PASS | cargo clippy --locked --workspace --all-targets -- -D warnings. Cargo separately warned about workspace authors, tauri-plugin-global-shortcut and window-vibrancy |
| Native host E2E | FAIL | Chromium host registration succeeded in the isolated HOME. Timeout waiting for the service worker before browser assertions |
| Video overlay E2E | FAIL | Service worker timeout after 10 s. Managed Chromium blocks unpacked extensions. Playwright browser download returned HTTP 403 |
| NSIS and Portable | SKIPPED | Windows guard rejected packaging on Linux |
| Windows executable, NSIS and ZIP sizes, idle RAM/CPU, startup and download throughput | NOT MEASURED | No native Windows artifacts or runtime |

The first script run exited 1. The final Linux rerun used the same command without
`-InstallDependencies` and wrote `/tmp/recheck.log`. Windows uses the release host
for E2E, while Linux reused the debug host.

### Extra tests marked ignored by Cargo

The additional results below refer to the 14 ignored tests above. They are separate
from the 490 passes. Each network case ran in a separate process to avoid shared
mutex poisoning. The initial build used
`cargo test --locked --workspace --exclude prism-app` (log `/tmp/test.log`).
For its generated prism-video test binaries, the loop in `/tmp/live.sh` used
`timeout 180 "$bin" --ignored --exact "$name"` for each test listed by
`"$bin" --ignored --list` in the library and live suites (log `/tmp/live.log`).

- PASS (3) — yt-dlp/Deno checksum installation, managed FFmpeg installation,
  and BtbN Linux archive verification and extraction after the test fix.
- FAIL (10) — the two macOS tool source checks and SponsorBlock could not
  establish proxy tunnels. Five YouTube cases and two LinkedIn cases encountered
  HTTP 403 from the proxy. Repeat with the required network access.
- SKIPPED (1) — no real iPhone HEIC fixture for PRISM_TEST_HEIC. Without it the
  test returns early, so a green runner result would provide no evidence.

The BtbN repository redirect no longer carries a release tag. The ignored test
now follows the existing installer's fallback to the latest asset and still
verifies the SHA-256 checksum. Only the test module changed. Recheck command
(log `/tmp/btbn.log`, one matching test passed in 25.50 s):

```bash
cargo test --locked --workspace --exclude prism-app --lib -- tools::tests::btbn_linux_tar_xz_download_and_extract --exact --ignored
```

### Supplemental Linux download measurements

The debug CLI downloaded a deterministic 32 MiB loopback file with a 4 MiB/s
per-connection cap during other build work. These figures describe the local
workload only. Every output matched the unthrottled reference byte for byte
(SHA-256 `6232ff51fabd53b88a578658c325c2469a2f77a86ad5c43b2de95d6c6e96a049`).
Times and rates are from prism-get, excluding the subsequent comparison.

| Requested connections | Seconds, three runs | MiB/s, three runs | Median MiB/s |
| --- | --- | --- | --- |
| 1 | 8.02, 8.05, 8.02 | 3.99, 3.97, 3.99 | 3.99 |
| 8 | 1.04, 1.02, 1.02 | 30.91, 31.31, 31.26 | 31.26 |

Reproduction after the workspace tests (log `/tmp/bench.log`):

```bash
cargo build --locked -p prism-testserver --bin prism-testserver
set -euo pipefail
dir=$(mktemp -d)
target/debug/prism-testserver --port 18901 --throttle 4M >"$dir/server.log" 2>&1 &
server=$!
trap 'kill "$server"' EXIT
url='http://127.0.0.1:18901/file/a.bin?size=33554432&seed=101'
curl -fsS --retry 4 --retry-connrefused "$url&throttle=0" -o "$dir/reference"
kill -0 "$server"
test "$(stat -c%s "$dir/reference")" = 33554432
sha256sum "$dir/reference"
for n in 1 8; do
  for rep in 1 2 3; do
    out="$dir/$n-$rep"
    mkdir "$out"
    target/debug/examples/prism-get "$url" -c "$n" -o "$out" 2>"$out/progress"
    cmp "$dir/reference" "$out/a.bin"
    echo "verified $n/$rep"
  done
done
```

### Changes and next run

The PowerShell runner now records separate outcomes and returns failure after
independent checks run. It builds a locked debug host for desktop tests, adds
prism-app and video overlay coverage, and selects the release host for Windows
E2E. It requests an explicit x64 MSVC target so the portable script and installer
use the same release tree. Windows-specific paths remain unverified. To roll
back, revert this validation commit on the task branch.

On an isolated Windows 10/11 x64 VM, install VS 2022 Desktop development with
C++, Windows SDK, WebView2, Rust stable MSVC with Clippy, Node 24 and npm 11.
Use a browser permitted to load unpacked extensions. Allow Playwright downloads
and the video test endpoints. From the repository root run

```powershell
pwsh -NoProfile -File scripts/lite/test-baseline.ps1 -InstallDependencies -IncludeExtensionE2E -BuildWindows *> baseline-windows.log
$LASTEXITCODE
```

Recheck the ignored cases with an actual PRISM_TEST_HEIC fixture and network
access. Record artifact sizes, launch-to-interactive time, idle working set and
CPU including WebView2 child processes, and repeat the controlled workload on
Windows. Verify capture, video and interrupted download recovery. Keep CORE-02
blocked until all required gates pass. No workflow dispatch, tag, release, PR or
merge was performed. Push triggers in ci.yml and pages.yml target main, and
release.yml targets version tags.

### Final rerun log extract (exit 1)

```text
==> Source : git rev-parse HEAD
==> Rust : rustc -vV
==> Cargo : cargo --version
==> Node : node --version
==> npm : npm --version
==> app build : npm run build --prefix app
PASS: app build
==> app typecheck : npm run typecheck --prefix app
PASS: app typecheck
==> app tests : npm test --prefix app
      Tests  138 passed (138)
PASS: app tests
==> extension build : npm run build --prefix extension
PASS: extension build
==> extension typecheck : npm run typecheck --prefix extension
PASS: extension typecheck
==> extension tests : npm test --prefix extension
      Tests  74 passed (74)
PASS: extension tests
==> Video overlay E2E : npm run e2e:video-overlay --prefix extension
browserContext.waitForEvent: Timeout 10000ms exceeded while waiting for event "serviceworker"
FAIL: Video overlay E2E - exit code 1
==> Rust tests : cargo test --locked --workspace --exclude prism-app --no-fail-fast
PASS: Rust tests
==> Debug host : cargo build --locked -p prism-native-host
PASS: Debug host
==> Desktop tests : cargo test --locked -p prism-app --no-fail-fast
PASS: Desktop tests
==> Native host E2E : npm run e2e --prefix extension
browserContext.waitForEvent: Timeout 10000ms exceeded while waiting for event "serviceworker"
FAIL: Native host E2E - exit code 1
==> Clippy : cargo clippy --locked --workspace --all-targets -- -D warnings
PASS: Clippy
     | Failed checks: Video overlay E2E, Native host E2E, Windows packaging
     | requires Windows
```
