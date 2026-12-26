---
name: superagent
description: Superagent workflow, plan waves review verify finish.
version: "0.1.0"
author: Niumination
license: MIT
domain: software-development
subdomain: sdlc
tags: [execution, subagent, parallel, review, swarm, orchestration, workflow]
metadata:
  hermes:
    tags: [execution, subagent, parallel, review, swarm, orchestration, workflow]
    related_skills: [brainstorming, writing-plans, subagent-driven-development, requesting-code-review, verification-before-completion, finishing-a-development-branch, ponytail-review]
---

# Superagent (Hermes mode)

> **Sumber:** OpenCode plugin `github:taylorelley/superagent` (MIT). Akademis: [README](https://github.com/taylorelley/superagent), [docs/superagent.md](https://github.com/taylorelley/superagent/blob/main/docs/superagent.md), [INSTALL.md](https://github.com/taylorelley/superagent/blob/main/.opencode/INSTALL.md), core `roster.js`, `presets.js`, `commands.js`, `permissions.js`.
> **Status di OpenCode:** plugin sudah diinstall + service restart (per session ini), `opencode plugin list` = `superagent` lokal.
> **Pada Hermes:** layer agent-team ini (roster specialist + structural permission + job board + council) tidak terinstall di Hermes — skill ini adalah adaptasinya. Wrapper workflow (brainstorm->plan->waves->review->verify) sudah ada di skill bank (`brainstorming`, `writing-plans`, `subagent-driven-development`, `requesting-code-review`, `verification-before-completion`, `finishing-a-development-branch`). Superagent di sini melengkapi wrapper itu: spesialis cetak dengan rules struktural dan job board.

## When to Use

Use this skill when building work as an agent-team workflow instead of letting one agent implement inline: brainstorm+plan first, then dispatch parallel specialist subagents in dependency waves, review each task diff, fix with max 5 rounds, verify before claiming done, then finish cleanly. Applies to any multi-step implementation whose task order is decomposable into independent waves.

## Installation (OpenCode)

Install the OpenCode plugin `github:taylorelley/superagent` (OpenCode 2 required; it does not load in OpenCode 1):

1. `opencode plugin add github:taylorelley/superagent` — adds the target to the global `opencode.json` `plugins` array.
2. `opencode service restart` — reload the server.
3. Verify with `opencode plugin list` — should show the plugin `local` under the plugins dir. If it still reports "No plugins found", the git-backed target did not load to the plugin dir: run the manual clone, restart again, re-verify:
   ```bash
   git clone --depth 1 https://github.com/taylorelley/superagent ~/.config/opencode/plugins/superagent
   opencode service restart
   opencode plugin list   # should list "superagent" local
   ```

**Pitfall:** `opencode plugin add` only registers the package in `opencode.json`; OpenCode 2 does not load a git-backed plugin entry until it exists as a directory under `<configDir>/plugins/`. Config changes reload automatically for npm/local entries, but a git-backed target can still show an empty plugin list until the manual clone + service restart. Always verify with `opencode plugin list` after any plugin install — a missing list entry means the layer did not load, even though the config edit succeeded.

## Prinsip inti

- **Main agent = scheduler, bukan implementer.** Main agent buat plan, dispatch specialist, review, reconcile. Main agent tidak menulis kode sendiri.
- **Plan dulu.** Brainstorming (klasifikasi spike/bounded/architectural) -> writing-plans (bite-sized tasks + Task Order & Dependencies + file-ownership claim) -> dispatch waves.
- **Wave paralel.** Tugas tanpa dependensi satu wave; terpisah worktree/branch di setiap host (GitHub worktree di OpenCode, delegasi isolasi di Hermes). Each task punya brief, report-file contract, review.
- **TDD, selalu.** RED-GREEN-REFACTOR per task.
- **Review sebelum merge.** Task review (spec + quality) -> fix loop (max 5 rounds, implementer-deep) -> whole-branch review -> finish.
- **Verify sebelum claim done.** Evidence (test output / command output) wajib.
- **Guardrails struktural.** Permission enforces role: implementer/worker tidak boleh dispatch subagent (structural, bukan promise). Reviewer tidak boleh edit. Orchestrator hanya tulis di `.superagent/` + `docs/superagent/`.

## Roster -> Hermes mapping (adaptasi: peran spesialis diterjemahkan ke profil/skill yang sudah ada; supervisor hanya router dan read/diagnosis, tidak implement)

| Agent Superagent | Hermes equivalen | Status |
|---|---|---|
| `superagent` (primary, orchestrator) | Orkestrator session ini (main agent) | Active: main agent sebagai scheduler |
| `implementer` | `delegate_task` worker (profile 802/803/7402 dll) | Active |
| `implementer-deep` | `delegate_task` worker dengan profile lebih kuat/model tiap-tingkat | Active |
| `task-reviewer` | Reviewer subagent (kanban review atau delegate_task scope kecil) | Active |
| `re-reviewer` | Fresh delegate_task pass (round 4-5) | Active |
| `code-reviewer` | Final whole-branch review | Active |
| `spec-reviewer` / `plan-reviewer` | `egm-comprehension` / `egm-structural-validator` | Active |
| `oracle` | Deep review dari `ultrathink` / `premortem` (architecture calls) | Active |
| `librarian` | `web_search` + `web_extract` + `grounded-citations` (external docs/API) | Active |

## Workflow execution

1. **Brainstorm dulu.** Gunakan `brainstorming`: klasifikasi spike/bounded/architectural, no code before approval.
2. **Write plan.** Gunakan `writing-plans`: ringkaskan spec jadi plan bite-sized dengan Task Order & Dependencies + file-ownership claim `<!-- superagent-ownership: write=<path>; read=<path> -->`. Simpan plan ke `docs/reports/` atau `docs/superpowers/plans/` sesuai konvensi registry.
3. **Dispatch waves.** Iterasi task berdasarkan dependency table:
   - Wave = set task yang saling lepas. `delegate_task` paralel (maks 10) untuk satu wave.
   - Setiap dispatch konteks: task brief, interfaces sebelumnya, path report file, ownership claim.
   - Parent (orkestrator) menulis kontrak bersama spesifik jika task>1 sama menyentuh file; satu penulis per file.
4. **Handle reports.** Implementer report: `DONE` -> review; `DONE_WITH_CONCERNS` -> address; `BLOCKED` -> assess + eskalsasi ke human.
5. **Task review.** Selalu. Dapatkan output spec compliance + quality assessment. Wajib, tidak skip.
6. **Fix loop.** Rounds 1-3 resume implementer (profiling lebih kuat). Rounds 4-5 fresh implementer + better model. Max 5 rounds per task.
7. **Complete task.** Ledger entry: `Task <N>: complete (commits <base>..<head>, review clean)`.
8. **Final review.** `requesting-code-review` untuk whole-branch.
9. **Verify before claim done.** Jalankan perintah verifikasi sendiri; bukti output, bukan claim worker.
10. **Finish.** Gunakan `finishing-a-development-branch`: verifikasi, lalu merge/PR/keep/discard, cleanup worktree.

## Guardrails di Hermes

- Main agent tidak menulis kode langsung. Kalau muncul kebutuhan inline small code, catat sebagai task ke plan lalu dispatch, jangan implement inline.
- Rule satu penulis per file (mengarah dari parallel fan-out).
- Approval gate pemilik tetap mengikat: side effect luar worktree (push, merge, deploy, kirim) -> STOP tunggu trigger eksplisit (`gas`/`kerjakan`/`fix`), `tahan dulu` -> STOP.
- Tidak run tanpa brainstorm approval: gunakan brainstorming dulu; kompleksitas menambah bobot, tidak turun.

## Presets (adaptasi Hermes)

| Preset Superagent | Hermes |
|---|---|
| `solo` (layer off) | Bermain default — wrapper skill bank aktif, tanpa job board/council |
| `team` (default) | Superagent mode: job board + roster specialist via delegate_task (main agent scheduler) |
| `council` | team + council: decision mahal dicari unanimous/majority dari model parallel |

## Kebijakan hapus/set ke solo

- Set preset solo tidak ada di Hermes (hanya wrapper). Kalau ingin plain mode, hilangkan job board + tidak gunakan delegate_task specialist (main agent inline biasa). Tidak perlu config khusus.

## Reference

- Detail OpenCode: cat `~/.config/opencode/plugins/superagent/docs/superagent.md`, `INSTALL.md`.
- Wrapper workflow: `brainstorming`, `writing-plans`, `subagent-driven-development`, `requesting-code-review`, `verification-before-completion`, `finishing-a-development-branch`.
- Over-engineering: `ponytail-review` (complement review).
- Jobs board ledger: catat di `docs/reports/superagent-ledger.md` (entry per task).
