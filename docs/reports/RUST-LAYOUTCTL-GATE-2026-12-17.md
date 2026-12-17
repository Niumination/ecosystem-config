# layoutctl 0–30 gate — 2026-12-17

Spike: `layoutctl` (deterministic JSON-fixture → layout-plan over `hypr-rust-layout-core`).
Workspace: `/Users/zaryu/.hermes/cache/scratch/rust-pilot-20261217` (scratch clone, not production).
No commit, no push, no production repo change, no web/UI migration.

Host: macOS 26.7.1, **x86_64** (Intel), rustc/cargo 1.98.1 (Homebrew).
Isolation: an extra rustup 1.29.4 + toolchain 1.98.1 was installed only under
`/Users/zaryu/.hermes/cache/scratch/rustup-env` (`RUSTUP_HOME`/`CARGO_HOME`), so
`~/.cargo` and `~/.rustup` were not touched. The isolated toolchain was for this
run only and is not currently present under `scratch/rustup-env`; the host
toolchain remains 1.98.1-x86_64-apple-darwin.

## 1. Current results

| Check | Command | Result |
| --- | --- | --- |
| Unit + CLI tests | `cargo test --workspace` | **52 passed / 0 failed** (29 `layout-core` unit + 23 `layoutctl` black-box) |
| Format | `cargo fmt --all -- --check` | exit 0, clean |
| Lints | `cargo clippy --workspace --all-targets -- -D warnings` | exit 0, no warnings |
| Clean release build | `cargo clean && cargo build --release --workspace` | exit 0, 43 s |
| Host binary | `target/release/layoutctl` | x86_64 Mach-O, **1,191,944 B** |
| arm64 release | `cargo build --release --target aarch64-apple-darwin` | exit 0, **1,183,232 B** |
| Windows check | `cargo check --target x86_64-pc-windows-gnu` | exit 0 |
| Windows release | `cargo build --release --target x86_64-pc-windows-gnu` | **exit 101** — missing `x86_64-w64-mingw32-dlltool` (see §2) |

Test count delta vs the 49/49 baseline: **+3 black-box tests** (fixture coverage),
same 29 core unit tests.

## 2. Cross-platform status

Initial state: Homebrew rustc ships **only** `x86_64-apple-darwin` std; `rustup`
is not installed, so cross targets were unavailable. First attempts for
`x86_64-pc-windows-msvc`, `x86_64-pc-windows-gnu`, `aarch64-apple-darwin` and
`aarch64-pc-windows-msvc` failed with `E0463: can't find crate for 'std'/'core'`
("target may not be installed"). After installing the isolated toolchain and
targets `aarch64-apple-darwin` + `x86_64-pc-windows-gnu`:

| Target | `cargo check` | `cargo build --release` | Executed? |
| --- | --- | --- | --- |
| `x86_64-apple-darwin` (host) | OK | OK, 1,191,944 B | Yes (all tests) |
| `aarch64-apple-darwin` | OK | OK, 1,183,232 B | **No** — exit 126 `Bad CPU type in executable` (Intel host; no arm64 runtime/Rosetta) |
| `x86_64-pc-windows-gnu` | OK | **FAIL at link**: `error calling dlltool 'x86_64-w64-mingw32-dlltool': No such file or directory` (fails while building `windows-sys` import libs) | No (no exe produced) |
| `x86_64-pc-windows-msvc`, `aarch64-pc-windows-msvc` | not attempted | not attempted | No MSVC/linker toolchain |

Interpretation: the code **compiles** for both non-host targets; the arm64
**link** succeeds, Windows **link** does not, and no non-host binary has been
**executed**. `x86_64-pc-windows-gnu` is the feasible Windows target here
(`x86_64-pc-windows-msvc` would need an MSVC toolchain). Installing
`brew install mingw-w64` would unblock the Windows link; it was not installed
to avoid changing the host environment, and a Windows exe still could not be
run without wine.

CI note: `.github/workflows/ci.yml` is macOS-only (fmt/clippy/test + macOS
packaging); there is no cross-target job, so cross builds are not protected in CI.

## 3. Fixture coverage (7 files: 5 valid, 2 negative)

| Fixture | Covers | Expected / observed |
| --- | --- | --- |
| `basic-two-windows.json` | happy path, focused window becomes master, exact geometry, work area with menu-bar inset | exit 0, placements `[2,1]` at `(12,36,944,1008)` / `(964,36,944,1008)` |
| `dialogs-and-exclusions.json` | roles, dialog policy, own/system/desktop exclusions, `can_move`/`can_focus` false, `--include-dialogs` | exit 0; 2 placed / 5 excluded by default; 3 placed with `--include-dialogs` |
| `min-size-exceeds-bounds.json` | minimum larger than work area, cap + `available_width/height` diagnostic | exit 0, monocle rect `(12,12,1896,1056)`, diagnostic `min_size_exceeds_bounds` |
| `rows-clamped.json` | `min_size_clamped` diagnostic, row layout with clamping | exit 0, 1 diagnostic, exact rects |
| `three-windows.json` (**new**) | 3-window BSP determinism (3 runs byte-identical), focused master, containment in work area, pairwise non-overlap, zero exclusions/diagnostics | exit 0, order `[2,1,3]`, counts `3/0/0`; rects `(12,36,1258.667,500)`, `(12,544,1258.667,500)`, `(1278.667,36,629.333,1008)` |
| `multi-display-unsupported.json` (**new, negative**) | schema `layout-fixture/v2` with two displays is **rejected**, not silently reduced to one display | exit 3, `fixture_schema`, message names v2 vs v1 |
| `error-duplicate-window-ids.json` (**new, negative**) | duplicate window id end-to-end without temp files | exit 4, `duplicate_window_id`, window 7 |

Tooling change required to make the v2 case honest: `fixture.rs` now parses a
header (`schema`) before the strict v1 deserialize, so a v2 file yields
`fixture_schema` instead of the misleading `fixture_parse: unknown field
'displays'`. `validate` keeps a defense-in-depth schema check. Cost: host binary
+5,400 B (+0.45%). The earlier `serde_json::Value` pre-check was rejected because
it added ~49 KB; the header-only two-pass parse avoids that.

## 4. Baseline comparison method

- Clean build: `cargo clean`, then `cargo build --release --workspace`; wall time
  with `date +%s` before/after; size with `ls -l`; arch with `file`.
- Startup: 30 sequential executions per case with `python3 subprocess` +
  `time.perf_counter`, report **median/min/max**; cases: `--version`,
  `basic-two-windows`, `three-windows`, `dialogs-and-exclusions`.
- Cross targets: isolated rustup cargo (`$CARGO_HOME/bin/cargo`) with
  `--target`, `check` first and `build --release` where a linker exists.
- Baseline figures from the handoff: 49/49 tests, 1,186,544 B, 0.0365 s median.

Comparison:

| Metric | Baseline | Current | Delta |
| --- | --- | --- | --- |
| Tests | 49 passed | 52 passed | +3 |
| Release binary (x86_64) | 1,186,544 B | 1,191,944 B | +5,400 B (+0.45%) |
| Startup, `--version` (median of 30) | 0.0365 s (prior figure) | 0.0089 s (min 0.0084 / max 0.0193) | not comparable — see below |
| Startup, fixture run (median of 30) | not recorded | 0.0082–0.0089 s | — |

Startup caveat: the prior 0.0365 s was **not reproducible** with direct execution
(0.0082–0.0089 s). `cargo run --release` measures 0.146–0.164 s (cargo overhead),
which is a different harness. The prior measurement conditions (direct vs
`cargo run`, host load, warm/cold cache) were not recorded, so this is **not**
evidence of a regression; the harness must be fixed before startup is gated.
Clean build time also varied (137 s in an earlier clean, 43 s in the final clean),
so build time is not a stable gate metric.

## 5. Go/no-go for the 30-day gate

**CONDITIONAL GO** for continued 0–30 day work on the spike, with three gates:

1. **Windows link**: install/use a MinGW toolchain (`brew install mingw-w64` or
   equivalent) and produce a linked Windows exe; a `cargo check` pass is not
   enough for a platform claim.
2. **arm64 execution**: run the arm64 macOS binary on an arm64 host (or an
   explicit emulator/CI runner) and record a smoke test; this Intel host cannot
   execute it (exit 126).
3. **Measurement harness**: record direct-binary vs `cargo run`, host, warmup and
   sample count before comparing startup numbers.

Do not start native OS integration (AX/Win32 adapters) until 1–2 produce executed
evidence. The fixture/CLI/core logic itself is green: determinism, exit codes
2/3/4/70, exclusion policy, clamp diagnostics, and negative inputs are covered.

No-go triggers: any silent acceptance of multi-display input; presenting clamp
overlap as guaranteed non-overlap; changing the fixture schema without a v2
migration path; or shipping a cross-platform claim based on `cargo check` only.

## 6. Risks

- **Single-display design**: `layout-core` and the fixture schema are single-display.
  Multi-monitor needs a v2 schema plus per-display planning; the new negative
  fixture makes the current refusal explicit instead of invisible.
- **Unlinked/unexecuted targets**: Windows link blocked by missing `dlltool`;
  arm64 built but not runnable on this Intel host. Neither is a runtime claim.
- **Clamp overlap**: `min_size_clamped` can overlap neighbours by design; the
  spike reports it, it does not resolve it (executor responsibility, documented).
- **Negative fixtures in `fixtures/`**: a glob like `fixtures/*.json` now includes
  exit-3/exit-4 inputs. The README example was changed to an explicit valid list;
  future tooling must not glob the directory blindly.
- **Baseline harness gap**: prior 0.0365 s is unreproduced; startup comparisons
  are not yet trustworthy.
- **Dirty tree**: `Cargo.toml`/`Cargo.lock` were already modified before this
  task (workspace member + lock) and `crates/layoutctl/` is untracked; nothing
  was committed. Review before any commit.

## 7. Files changed (scratch clone only)

- `crates/layoutctl/src/fixture.rs` — schema header pre-check, defense-in-depth
  `validate`, comment explaining the v2 classification fix.
- `crates/layoutctl/tests/cli.rs` — 3 new tests + rect overlap/containment
  helpers.
- `crates/layoutctl/README.md` — fixture list (7), test count 23, structure,
  explicit valid-fixture example, multi-display rejection noted.
- New: `crates/layoutctl/fixtures/three-windows.json`
- New: `crates/layoutctl/fixtures/multi-display-unsupported.json`
- New: `crates/layoutctl/fixtures/error-duplicate-window-ids.json`
- New: `docs/reports/RUST-LAYOUTCTL-GATE-2026-12-17.md` (this report)

## 8. Verification commands (verbatim, final)

```sh
cd /Users/zaryu/.hermes/cache/scratch/rust-pilot-20261217
cargo fmt --all -- --check                       # exit 0
cargo clippy --workspace --all-targets -- -D warnings   # exit 0
cargo test --workspace                           # 29 + 23 passed, 0 failed
cargo clean && cargo build --release --workspace # exit 0, 43 s
ls -l target/release/layoutctl                   # 1,191,944 B, x86_64
./target/release/layoutctl crates/layoutctl/fixtures/three-windows.json   # exit 0
./target/release/layoutctl crates/layoutctl/fixtures/multi-display-unsupported.json # exit 3
./target/release/layoutctl crates/layoutctl/fixtures/error-duplicate-window-ids.json # exit 4

# cross (isolated rustup in scratch/rustup-env)
cargo check --target aarch64-apple-darwin --workspace                    # exit 0
cargo build --release --target aarch64-apple-darwin --workspace          # exit 0, 1,183,232 B
./target/aarch64-apple-darwin/release/layoutctl --version                # exit 126 Bad CPU type
cargo check --target x86_64-pc-windows-gnu --workspace                   # exit 0
cargo build --release --target x86_64-pc-windows-gnu --workspace         # exit 101, dlltool missing
```