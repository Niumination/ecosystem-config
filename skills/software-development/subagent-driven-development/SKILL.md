---
name: subagent-driven-development
description: "Use when executing implementation plans with independent tasks in the current session — dispatches fresh subagent per task with two-stage review."
domain: software-development
subdomain: sdlc
tags: [execution, subagent, parallel, review, swarm, orchestration]
version: "1.1"
author: obra/superpowers + Niumination
source: superpowers
license: MIT
---

# Subagent-Driven Development

> **Sumber:** Diadaptasi dari `obra/superpowers` (MIT).

Eksekusi plan dengan dispatch fresh subagent per task, task review (spec compliance + code quality) setelah setiap task, dan broad whole-branch review di akhir.

**Core principle:** Fresh subagent per task + task review + broad final review = high quality, fast iteration.

**Integrasi Niumination:** Ini adalah **layer orchestration** — melengkapi `writing-plans` (plan) dan `requesting-code-review` (review). Bekerja dengan agent swarm Hermes.

## Rulings, Not Stalls — Adaptasi Niumination

Upstream menyuruh agent terus bekerja antar task dan hanya berhenti pada empat kondisi. Di ekosistem ini pola itu **dimodifikasi**: keputusan teknis boleh dicatat dan dijalankan, tetapi approval gate pemilik tetap mengikat.

| Situasi | Tindakan |
|---|---|
| Ambiguitas teknis di dalam scope yang sudah disetujui | Catat ruling, lanjut tanpa bertanya |
| Konflik antar task yang tidak menyentuh file thread lain | Catat ruling, lanjut |
| Perubahan desain yang sudah disetujui | STOP, minta persetujuan |
| File kunci: `SOUL.md`, `AGENTS.md`, config, kredensial | STOP, minta persetujuan |
| Aksi destruktif atau berisiko | STOP, tunggu trigger eksplisit: `gas`, `kerjakan`, `fix` |
| Side effect di luar worktree: push, merge, deploy, kirim ke orang | STOP, minta izin |
| Pemilik mengatakan `tahan dulu` | STOP. Tidak ada ruling yang boleh mengabaikannya |

Format ledger: `Ruling: <keputusan> — <alasan> — <biaya bila salah> | Task: <N> | Scope: <path yang disetujui>`

Ruling bukan izin keluar scope. Bila keputusan mengubah desain, menambah file di luar rencana, atau menyentuh file kunci, itu bukan ruling — itu permintaan persetujuan.

## The Process

```dot
digraph sdd_process {
    "Setup: worktree, ledger, read plan" [shape=box];
    "Dispatch implementer subagent per task" [shape=box];
    "Generate review package" [shape=box];
    "Dispatch task reviewer" [shape=box];
    "Spec ✅ and quality ✅?" [shape=diamond];
    "Fix loop (max 5 rounds)" [shape=box];
    "Append completion to ledger" [shape=box];
    "More tasks?" [shape=diamond];
    "Final whole-branch review" [shape=box];
    "Finishing-a-development-branch" [shape=doublecircle];

    "Setup: worktree, ledger, read plan" -> "Dispatch implementer subagent per task";
    "Dispatch implementer subagent per task" -> "Generate review package";
    "Generate review package" -> "Dispatch task reviewer";
    "Dispatch task reviewer" -> "Spec ✅ and quality ✅?";
    "Spec ✅ and quality ✅?" -> "Append completion to ledger" [label="yes"];
    "Spec ✅ and quality ✅?" -> "Fix loop (max 5 rounds)" [label="no"];
    "Fix loop (max 5 rounds)" -> "Append completion to ledger";
    "Append completion to ledger" -> "More tasks?";
    "More tasks?" -> "Dispatch implementer subagent per task" [label="yes"];
    "More tasks?" -> "Final whole-branch review" [label="no"];
    "Final whole-branch review" -> "Finishing-a-development-branch";
}
```

## Model Selection

| Task Type | Model Tier |
|-----------|-----------|
| Mechanical (1-2 files, complete spec) | Fast, cheap |
| Integration (multi-file, coordination) | Standard |
| Architecture & design | Most capable |
| Final review | Most capable |
| Fix loop rounds 4-5 | One tier above stuck implementer |

## The Task Loop

### 1. Dispatch Implementer

- Run `task-brief` script untuk extract task text
- Dispatch prompt harus mengandung: (1) konteks task, (2) path brief, (3) interfaces dari task sebelumnya, (4) path report file
- Jangan paste accumulated history ke dispatch
- Record BASE commit sebelum dispatch

### 2. Handle Report

Implementer report status:
- **DONE:** Generate review package, dispatch reviewer
- **DONE_WITH_CONCERNS:** Baca concerns, address sebelum review
- **NEEDS_CONTEXT:** Provide missing context, re-dispatch
- **BLOCKED:** Assess blocker, eskalasi ke human jika perlu

### 3. Review Task

- **Wajib** — jangan skip
- Reviewer dapat: brief path, report path, review package, global constraints
- Output: spec compliance ✅/❌ + quality assessment

### 4. Fix Loop

- Rounds 1-3: Resume original implementer
- Rounds 4-5: Fresh implementer, more capable model
- Max 5 rounds per task
- Re-review scoped ke fix diff only

### 5. Complete Task

Ledger entry: `Task <N>: complete (commits <base>..<head>, review clean)`

## Final Review

- Whole-branch review via `requesting-code-review`
- Satu fix dispatch untuk semua findings
- Satu scoped re-review
- Adjudicate residual findings

## Finish

- Hapus workspace (`rm -rf <workspace>`)
- Panggil `finishing-a-development-branch`

## Parallel Fan-Out (bukan sekuensial)

Untuk pekerjaan yang terbagi natural (dokumen + situs + script sync), dispatch beberapa child **paralel dalam satu delegate_task** alih-alih rantai task-review sekuensial di atas. Pola yang terbukti:

1. **Parent menulis kontrak bersama di spec SEBELUM dispatch** — skema file yang disentuh >1 child (mis. `data.json`: field, urut terbaru-dulu) ditulis eksplisit di prompt tiap child yang relevan. Child tidak bernegosiasi satu sama lain.
2. **Satu penulis per file bersama.** Bila dua child sama-sama menghasilkan file yang sama (seed vs generator), urutkan mereka atau tunjuk satu penulis — dua penulis paralel = yang selesai terakhir menimpa tanpa jejak.
3. **Child write-only, parent yang mengintegrasikan.** Child dilarang commit/push/deploy dan dilarang mengedit file di luar daftarnya. Parent menjalankan scan, commit, push, deploy — menghindari `index.lock` race dan commit setengah jadi.
4. **Verifikasi output child dengan perintah sendiri** (file ada, JSON valid, scan exit 0) sebelum mengklaim selesai — self-report child bukan bukti.
5. Bila child gagal di tengah, re-dispatch dengan spec yang sama; file tulisannya yang setengah jadi diperiksa sebelum ditimpa.

Mode ini untuk build paralel yang batasnya jelas. Mode sekuensial + review di atas tetap untuk pekerjaan yang urutannya saling mengunci atau berisiko.

## Integrasi Ekosistem

| Skill | Hubungan |
|-------|----------|
| `writing-plans` | **Input:** plan untuk dieksekusi |
| `verification-before-completion` | Verifikasi tiap task sebelum complete |
| `requesting-code-review` | Final review menggunakan skill ini |
| `finishing-a-development-branch` | **Output:** cleanup setelah semua selesai |
| `ponytail-core` | Subagent harus kode minimal — YAGNI |
