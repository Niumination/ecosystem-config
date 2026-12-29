# Repo Evaluation Checklist

Use this to turn an external repo into a decision without overclaiming. Keep a short evidence table: claim, how checked, result.

## 1. Identity and maintenance
- `git ls-remote <url>` / `git ls-remote --tags <url>` for branch/tag reachability.
- Clone shallow to scratch: `git clone --depth 1 <url> <scratch>/<repo>`.
- `git log -1 --format='%H%n%ad%n%s' --date=iso`; `git describe --tags --always` if tags exist.
- Read package manifest (`Cargo.toml`, `package.json`, `pyproject.toml`, etc.) for version, toolchain, license, scripts, and dependencies.
- Compare release docs/latest tag with the manifest. If they differ, report which one you inspected and whether the branch is ahead/unreleased.

## 2. Claims vs verification
- Extract the headline claims from README: performance, size, platform support, model support, safety guarantees.
- For each headline claim, decide: documented only / locally checked / not checked.
- Do not turn a benchmark image or badge into a measurement. If the repo includes benchmark docs, say they are the project's claims unless you reproduce them.

## 3. Build and test
- Read build instructions and CI workflows before running anything. Note required toolchain, system deps, features, and platform.
- Static: `cargo metadata --no-deps` (Rust), `node -e`/package scripts, `python3 -m py_compile`/equivalent if safe.
- Build/test only if appropriate and permitted. Record the exact command, exit code, and scope. If skipped, write "not run" and the reason; do not infer from CI.
- Check test scope: unit/integration/native/platform tests; whether they require display, network, credentials, or hardware.

## 4. Security and governance
- License: primary license, dual licensing, third-party notices; check `NOTICE`/`THIRD_PARTY_LICENSES` if present.
- Signing/notarization/audit: read SECURITY/audit sections; note pending/unsigned/not-notarized/no-independent-audit.
- Supply chain: action pinning, lockfiles, dependency count/source, install script behavior, update mechanism.
- High-risk surface: input injection, screen/audio capture, IPC/socket permissions, secrets, network egress, file writes, privilege. Look for tests/threat model around those paths.
- Platform matrix: feature flags, capture-only vs input-capable, OS/arch gaps, hardware requirements.

## 5. Integration fit
- Exposure: CLI, MCP/stdio, local HTTP/WebSocket, library, plugin/host integration.
- Permission model: who can act, confirmation/approval, stop/takeover, undo/recovery, session scoping.
- Config/secret storage: plaintext vs keychain/ACL, migration, telemetry/local history, data egress.
- Host compatibility: shell/MCP/OS/display assumptions; what the user must install or grant.
- Upgrade path: config/schema version, migration command, breaking-change policy.

## Decision matrix
| Finding | Report as |
|---|---|
| Claimed but not checked | "Documented; not verified" |
| Locally checked and passed | "Verified: command/scope" |
| Build/test skipped | "Not run; CI/status only" |
| Docs/manifest/release mismatch | "Version skew: <doc> vs <manifest/tag>" |
| Unsigned/notarized/no audit | "Distribution risk: verify checksum/build from source" |
| High-risk input/capture with weak stop/permission story | "Adoption blocker or pilot-only with controls" |

## Output shape
1. Verdict and one-sentence reason.
2. What is verified vs claimed vs not checked.
3. Top 3 risks/limitations, each with the evidence or "not checked".
4. Minimal next action/command, and what approval is needed before install/integration.