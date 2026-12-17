# layoutctl 0–30 gate — 2026-12-17 (updated)

Spike: `layoutctl` (deterministic JSON-fixture → layout-plan over `hypr-rust-layout-core`).
Workspace: `/Users/zaryu/.hermes/cache/scratch/rust-pilot-20261217` (scratch clone, not production).
No commit, no push, no production source change, no web/UI migration.

Host: macOS 26.7.1, **x86_64** (Intel), rustc/cargo 1.98.1 (Homebrew).
Isolation: cross builds use a separate rustup 1.98.1 + toolchain under
`/Users/zaryu/.hermes/cache/scratch/rustup-env2` (`RUSTUP_HOME`) and
`/Users/zaryu/.hermes/cache/scratch/cargo-env2`; `~/.cargo` and `~/.rustup` were not
modified. The isolated toolchain is for this run only. Host builds must run with the
isolated vars unset (`env -u RUSTUP_HOME -u CARGO_HOME -u DYLD_LIBRARY_PATH
PATH=/usr/local/bin:/usr/bin:/bin`); otherwise the shell leaks the cross toolchain
into host builds (this caused one aborted test run, re-run clean).

Updated after: Windows GNU link success, repaired MinGW toolchain, and a recorded
30-run startup harness. All numbers below were produced in this session unless marked
"prior".

## 1. Current results

| Check | Command / artifact | Result |
| --- | --- | --- |
| Unit + CLI tests | `cargo test --workspace` (clean env) | **52 passed / 0 failed** (29 `layout-core` + 23 `layoutctl`) |
| Format | `cargo fmt --all -- --check` | exit 0, clean |
| Lints | `cargo clippy --workspace --all-targets -- -D warnings` | exit 0, no warnings |
| Host release | `target/release/layoutctl` | x86_64 Mach-O, **1,191,944 B**, sha256 `e336e8764e8e26ddd9a8e2bbf1b86e38c07902e7220cd157ec9071bdc511ee5d`; incremental build 0.17 s (prior clean build 43 s) |
| arm64 release (clean, isolated toolchain) | `target/.../aarch64-apple-darwin/release/layoutctl` | arm64 Mach-O, **1,248,552 B**, sha256 `22c76790945fbaf92b9a5e3f0f433bb2a8a94343b9b847338bf8d3c5e3df8449`; build warning: `stripping debug info with rust-objcopy failed: SIGABRT` (unstripped; prior stripped build was 1,183,232 B / `273605aa…`) |
| Windows GNU release (repaired toolchain) | `target/x86_64-pc-windows-gnu/release/layoutctl.exe` | **exit 0**, PE32+ console x86-64, **2,490,282 B**, sha256 `8d0ada898395984082440e1f0800f5577f70ddcab0cb009391f90a22df855061`; **not executed** (no Windows runtime/wine) |
| Startup harness, direct exec | 30 measured + 3 warmup per case | all cases exit-code-correct and byte-deterministic; medians 10.428–10.834 ms (see §4) |
| Startup harness, `cargo run` | 30 measured + 3 warmup per case | all cases pass; medians 122.635–131.213 ms (see §4) |

Test count delta vs the 49/49 baseline: **+3 black-box tests** (fixture coverage),
same 29 core unit tests. No `layoutctl` source change was needed for this session's
gates; the 52/52 result is re-verified.

## 2. Cross-platform status and toolchain repair

Initial state: Homebrew rustc ships only `x86_64-apple-darwin` std; the isolated
toolchain supplied `aarch64-apple-darwin` + `x86_64-pc-windows-gnu` std.

| Target | `cargo check` | `cargo build --release` | Executed? |
| --- | --- | --- | --- |
| `x86_64-apple-darwin` (host) | OK | OK, 1,191,944 B | Yes (all tests/harness) |
| `aarch64-apple-darwin` | OK | OK, 1,248,552 B (unstripped, see §1) | **No** — exit 126 `Bad CPU type in executable` (Intel host; no arm64 runtime/Rosetta) |
| `x86_64-pc-windows-gnu` | OK | **OK after toolchain repair**, 2,490,282 B PE32+ | No — no Windows runtime/wine; link/PE headers verified |
| `x86_64-pc-windows-msvc`, `aarch64-pc-windows-msvc` | not attempted | not attempted | No MSVC/linker toolchain; CI untested |

### 2.1 Windows: what was needed

1. Obtained the Homebrew `mingw-w64` 14.0.0_3 sonoma (x86_64) bottle
   (sha256 `623551323695d700a811c0243cba59cfff7d31a9e42f66ae02cf7d84b9cbcb00`,
   361,002,544 B) and extracted it to
   `scratch/mingw-root2/14.0.0_3` (verified against the bottle manifest). No
   `brew install` of the formula was required; the bottle stays in scratch.
2. The bottle's `toolchain-x86_64/x86_64-w64-mingw32/lib/crt2.o` is **corrupt**:
   its symbol string-table length field is `0x20000` (131,072) while the file ends
   after the following section-name table (~2.8 KB), so the symbol string data is
   missing. Both BFD and LLD reject it
   (`bad string table size 131072`, `string table empty`), so every final link fails
   on `crt2.o`.
3. Rebuilt the startup object from the matching mingw-w64-crt v14.0.0 source:
   `crt/crtexe.c` with `-D_SYSCRT=1` and the mingw/source include paths
   (10,000 B object, defines `mainCRTStartup`), and replaced the scratch copy of
   `crt2.o`. A trivial C program then linked to a PE32+ exe, and `layoutctl` linked.
4. The bottle's tools carried unrelocated `@@HOMEBREW_PREFIX@@` dylib paths
   (zstd, isl, libmpc, mpfr, gmp). The scratch copy was patched to `/usr/local/opt/...`
   (21 toolchain binaries + 12 sysroot binaries); `isl`/`libmpc`/`mpfr` were installed
   via Homebrew (gmp/zstd already present). `windows-sys` import libs were generated
   with an `llvm-dlltool` shim; the final link used the patched GCC 16.2.0/ld.
5. Build invocation (isolated cargo + mingw PATH):
   `cargo build --release --target x86_64-pc-windows-gnu --workspace` → exit 0.
   Imports observed: KERNEL32, USERENV, WS2_32, api-ms-win-crt-*, bcryptprimitives,
   ntdll.

**Reproducibility caveat:** a stock, untouched mingw-w64 bottle still fails at the
corrupt `crt2.o`; the Windows link result depends on the documented scratch repair
(rebuild `crt2.o` + patch dylib paths). It is not a clean `brew install` + `cargo`
result. Windows **runtime** execution remains unverified (no Windows/wine here);
the gate condition was build/link, which is satisfied.

### 2.2 arm64 execution: UNCHECKED

The arm64 binary is a valid arm64 Mach-O, but this Intel host cannot execute it:
`./target/aarch64-apple-darwin/release/layoutctl --version` → exit 126
`Bad CPU type in executable`. No `qemu-aarch64`/`qemu-aarch64-static`/
`qemu-system-aarch64` is installed; qemu user-mode emulates Linux ELF, not macOS
Mach-O, and a `qemu-system-aarch64` macOS guest is not a valid smoke test here.
There is no arm64 hardware/VM on this host. Therefore arm64 execution is
**UNCHECKED with exact reason**, not a pass.

CI note: `.github/workflows/ci.yml` is macOS-only (fmt/clippy/test + macOS
packaging); there is no cross-target job, so cross builds are not protected in CI.

## 3. Fixture coverage (7 files: 5 valid, 2 negative)

Unchanged from the prior report; re-verified by the 52/52 suite.

| Fixture | Covers | Expected / observed |
| --- | --- | --- |
| `basic-two-windows.json` | happy path, focused window becomes master, exact geometry, work area with menu-bar inset | exit 0, placements `[2,1]` at `(12,36,944,1008)` / `(964,36,944,1008)` |
| `dialogs-and-exclusions.json` | roles, dialog policy, own/system/desktop exclusions, `can_move`/`can_focus` false, `--include-dialogs` | exit 0; 2 placed / 5 excluded by default; 3 placed with `--include-dialogs` |
| `min-size-exceeds-bounds.json` | minimum larger than work area, cap + `available_width/height` diagnostic | exit 0, monocle rect `(12,12,1896,1056)`, diagnostic `min_size_exceeds_bounds` |
| `rows-clamped.json` | `min_size_clamped` diagnostic, row layout with clamping | exit 0, 1 diagnostic, exact rects |
| `three-windows.json` | 3-window BSP determinism (3 runs byte-identical), focused master, containment in work area, pairwise non-overlap, zero exclusions/diagnostics | exit 0, order `[2,1,3]`, counts `3/0/0`; rects `(12,36,1258.667,500)`, `(12,544,1258.667,500)`, `(1278.667,36,629.333,1008)` |
| `multi-display-unsupported.json` (negative) | schema `layout-fixture/v2` with two displays is **rejected**, not silently reduced | exit 3, `fixture_schema`, message names v2 vs v1 |
| `error-duplicate-window-ids.json` (negative) | duplicate window id end-to-end without temp files | exit 4, `duplicate_window_id`, window 7 |

Tooling change from the prior run: `fixture.rs` parses a header (`schema`) before the
strict v1 deserialize, so v2 yields `fixture_schema` instead of a misleading unknown
field; `validate` keeps defense-in-depth. Cost: host binary +5,400 B (+0.45%).

## 4. Startup harness (recorded)

New harness: `scripts/startup-harness.py` (scratch). It executes the **absolute
binary directly** (no shell, no cargo), discards 3 warmup runs, then measures 30
sequential runs per case with `time.perf_counter` around `subprocess.run`. It records
per-case median/min/max/mean/p95, every exit code, stdout/stderr SHA-256, one
representative output, host `uname`/loadavg, binary size/SHA, and the full sample
list. JSON: `docs/reports/startup-harness-direct-2026-12-17.json` and
`...-cargo-run-2026-12-17.json`.

Cases: `--version`, `basic-two-windows`, `three-windows`,
`dialogs-and-exclusions` (exit 0), `multi-display-unsupported` (exit 3),
`error-duplicate-window-ids` (exit 4).

Direct exec (host loadavg 2.98/2.38/3.28; binary 1,191,944 B, sha `e336e876…`):

| Case | Median | Min | Max | Exit | Deterministic |
| --- | ---: | ---: | ---: | --- | --- |
| `--version` | 10.428 ms | 10.183 | 11.651 | 0 | yes |
| `basic-two-windows` | 10.679 ms | 10.344 | 27.684 | 0 | yes |
| `three-windows` | 10.834 ms | 10.330 | 12.836 | 0 | yes |
| `dialogs-and-exclusions` | 10.537 ms | 10.246 | 11.702 | 0 | yes |
| `multi-display-unsupported` | 10.487 ms | 10.216 | 11.125 | 3 | yes |
| `error-duplicate-window-ids` | 10.512 ms | 10.332 | 11.483 | 4 | yes |

`cargo run --release --quiet` (host loadavg 5.17/3.63/3.64; same binary):

| Case | Median | Min | Max | Exit | Deterministic |
| --- | ---: | ---: | ---: | --- | --- |
| `--version` | 130.339 ms | 122.995 | 161.478 | 0 | yes |
| `basic-two-windows` | 122.635 ms | 115.496 | 152.725 | 0 | yes |
| `three-windows` | 124.034 ms | 117.906 | 178.213 | 0 | yes |
| `dialogs-and-exclusions` | 131.213 ms | 120.293 | 156.293 | 0 | yes |
| `multi-display-unsupported` | 123.733 ms | 118.392 | 155.000 | 3 | yes |
| `error-duplicate-window-ids` | 123.955 ms | 116.090 | 133.936 | 4 | yes |

Interpretation / caveats:

- The ~10.2–10.4 ms floor is mostly **harness + fork/exec** (Python
  `subprocess.run`), not pure binary startup; it cannot resolve sub-millisecond
  differences. Use it for regression trends, not as an absolute startup SLA.
- The one 27.684 ms basic-two-windows sample is an outlier; median/min are stable.
- `cargo run` medians (~123–131 ms) are cargo wrapper overhead, consistent in
  magnitude with the prior 146–164 ms figure.
- The prior 0.0365 s was not reproducible with direct exec; the prior 0.0089 s was
  measured under different conditions (different harness/host load). These new
  numbers are the recorded baseline with the harness fixed; they are **not**
  comparable to either prior figure without the harness/load metadata.
- Clean build time is not a stable gate metric (prior clean 43 s; this session's
  incremental host rebuild 0.17 s).

## 5. Go/no-go for the 30-day gate

| Gate | Status | Evidence / blocker |
| --- | --- | --- |
| 1. Windows link (linked exe, not just `check`) | **PASS** | exit 0, 2,490,282 B PE32+ exe; caveat: stock bottle `crt2.o` corrupt, scratch repair required; not executed on Windows |
| 2. arm64 execution (run the arm64 binary) | **UNCHECKED / BLOCKED** | exit 126 `Bad CPU type`; Intel host, no arm64 runtime/VM, no applicable qemu |
| 3. Measurement harness (direct vs cargo run, host, warmup, samples) | **PASS** | 30+3 per case, direct and cargo-run, exit codes/determinism/medians in JSON |

**CONDITIONAL GO** for continued 0–30 day spike work, with two caveats:

1. Do **not** start native OS integration (AX/Win32 adapters) until arm64 executes on
   arm64 hardware/CI or an explicit macOS arm64 runtime/VM is provided. Windows
   build/link is available, but Windows runtime execution is also unverified; add a
   Windows smoke test (wine or a Windows runner) if the gate requires runtime evidence.
2. Treat the Windows link result as **repair-dependent**: document the `crt2.o`
   rebuild/dylib-path patches in any reproducible build recipe, or the stock bottle
   will fail again.

No-go triggers unchanged: silent acceptance of multi-display input; presenting clamp
overlap as guaranteed non-overlap; changing the fixture schema without a v2 migration
path; shipping a cross-platform claim based on `cargo check` only.

## 6. Risks

- **Stock bottle `crt2.o` corruption** (x86_64 and i686): the Windows build depends
  on rebuilding that object in the scratch toolchain. A clean user environment will
  reproduce the old exit 101 unless the repair is applied. This is the main
  reproducibility blocker.
- **Unlinked/unexecuted targets**: arm64 is built but not runnable here (exit 126);
  Windows is linked but not executed. Neither is a runtime claim.
- **Harness floor/overhead**: direct ~10.4 ms includes Python subprocess overhead;
  absolute startup is not isolated. Load varied 2.4–5.2 between runs; JSON records
  loadavg. One outlier (27.684 ms) does not affect medians.
- **Single-display design**: `layout-core`/fixture schema are single-display; the
  negative fixture makes refusal explicit.
- **Clamp overlap**: `min_size_clamped` can overlap neighbours by design; reported,
  not resolved (executor responsibility).
- **Negative fixtures in `fixtures/`**: a blind glob now includes exit-3/exit-4 inputs;
  README uses an explicit valid list.
- **Dirty tree**: `Cargo.toml`/`Cargo.lock` were already modified before this task
  (workspace member + lock) and `crates/layoutctl/` is untracked; nothing committed.
  Review before any commit.

## 7. Files changed

Scratch clone (not production source):
- `scripts/startup-harness.py` — new 30+3 direct-exec / cargo-run harness with JSON
  records, exit-code and determinism checks.
- `docs/reports/startup-harness-direct-2026-12-17.json`,
  `docs/reports/startup-harness-cargo-run-2026-12-17.json` — raw samples/metadata.
- `docs/reports/RUST-LAYOUTCTL-GATE-2026-12-17.md` — this report (scratch copy
  synced from the production report).
- Scratch toolchain artifacts (not repo, not committed): `mingw-root2` (bottle
  extraction), `mingw-bin/x86_64-w64-mingw32-dlltool` (llvm-dlltool shim),
  `rustup-env2`/`cargo-env2` (isolated 1.98.1 + targets), `mingw-src`
  (mingw-w64-crt v14.0.0 source), rebuilt `crt2.o` inside the scratch toolchain,
  verified bottle tarball. `~/.cargo`/`~/.rustup` untouched; Homebrew
  `isl`/`libmpc`/`mpfr` installed and `brew install lld` attempted/failed (no change).

Production repo: this report file (tracked doc) updated; **no commit/push**, no
`layoutctl` source change, no web/UI change.

## 8. Verification commands (verbatim, final)

```sh
cd /Users/zaryu/.hermes/cache/scratch/rust-pilot-20261217

# Host tests/build (clean env; do not leak the isolated cross toolchain)
E="env -u RUSTUP_HOME -u CARGO_HOME -u DYLD_LIBRARY_PATH PATH=/usr/local/bin:/usr/bin:/bin"
$E /usr/local/bin/cargo test --workspace                 # 29 + 23 passed, 0 failed
$E /usr/local/bin/cargo build --release --workspace      # 1,191,944 B, sha e336e876…

# fmt/clippy (isolated 1.98.1 cargo + its rustup home; same compiler version)
export RUSTUP_HOME=/Users/zaryu/.hermes/cache/scratch/rustup-env2
TCB=/Users/zaryu/.hermes/cache/scratch/rustup-env2/toolchains/1.98.1-x86_64-apple-darwin
export PATH="$TCB/bin:/usr/local/bin:/usr/bin:/bin"
env -u CARGO_HOME -u DYLD_LIBRARY_PATH cargo fmt --all -- --check        # exit 0
env -u CARGO_HOME -u DYLD_LIBRARY_PATH cargo clippy --workspace --all-targets -- -D warnings  # exit 0

# Startup harness (direct and cargo-run; 30 measured + 3 warmup per case)
python3 scripts/startup-harness.py --iterations 30 --warmup 3 \
  --out docs/reports/startup-harness-direct-2026-12-17.json
python3 scripts/startup-harness.py --cargo-run --iterations 30 --warmup 3 \
  --out docs/reports/startup-harness-cargo-run-2026-12-17.json

# arm64 (build OK, execute blocked on Intel)
TCB=/Users/zaryu/.hermes/cache/scratch/rustup-env2/toolchains/1.98.1-x86_64-apple-darwin
env -u CARGO_HOME -u DYLD_LIBRARY_PATH PATH="$TCB/bin:/usr/local/bin:/usr/bin:/bin" \
  RUSTUP_HOME=/Users/zaryu/.hermes/cache/scratch/rustup-env2 \
  CARGO_TARGET_DIR=/tmp/arm64-clean2 "$TCB/bin/cargo" build --release \
  --target aarch64-apple-darwin --workspace
# 1,248,552 B, sha 22c76790…; strip warning: rust-objcopy SIGABRT
./target/aarch64-apple-darwin/release/layoutctl --version   # exit 126 Bad CPU type

# Windows GNU (repaired scratch toolchain; isolated cargo 1.98.1)
export PATH="/Users/zaryu/.hermes/cache/scratch/mingw-root2/14.0.0_3/toolchain-x86_64/bin:/Users/zaryu/.hermes/cache/scratch/rustup-env2/toolchains/1.98.1-x86_64-apple-darwin/bin:$PATH"
cargo build --release --target x86_64-pc-windows-gnu --workspace   # exit 0
# target/x86_64-pc-windows-gnu/release/layoutctl.exe
# 2,490,282 B, sha 8d0ada89…, PE32+ console x86-64; not executed (no wine)
```

Toolchain repair notes for reproduction:

```sh
# bottle (verified sha256) extracted to scratch/mingw-root2/14.0.0_3
# 1) replace corrupt crt2.o with a fresh build of crt/crtexe.c (mingw-w64-crt v14.0.0):
#    x86_64-w64-mingw32-gcc -D_SYSCRT=1 -I<mingw include> -I<src>/include -I<src>/crt \
#      -c crt/crtexe.c -o crt2.o
# 2) patch @@HOMEBREW_PREFIX@@ dylib paths in the scratch copy to /usr/local/opt/...
# 3) windows-sys import libs via llvm-dlltool shim; final link via patched gcc/ld
```