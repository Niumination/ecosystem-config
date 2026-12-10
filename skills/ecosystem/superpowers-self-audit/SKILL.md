---
name: superpowers-self-audit
description: Reflect past failures against Superpowers processes.
---

# Self-Audit: GPU Notebook Debugging (v3→v6, 25 Nov)

## What went wrong

1. **Rushed to code** — push v3 tanpa brainstorming (solusi pip wheel tidak pernah ditanyakan).
2. **Ignored evidence** — v4: error `FileNotFoundError /tmp/llama-server.log` diagnostic cell itu sendiri, bukan ganti sel lain.
3. **Guesswork over research** — v5 nebak `/usr/local/cuda/lib64`, padahal Kaggle simpan di `/opt/conda/lib/python*/site-packages/nvidia/*/lib`.

## Lessons

- **Systematic-debugging Phase 2 = STOP.** Sebelum v5, jalankan `find /opt/conda /usr/local -name 'libcublas*.so*'` dulu — 30 detik vs 3 iterasi push.
- **Verification gate:** sebelum push v{N}, wajib:
  - [ ] `ldd binary | grep 'not found'` == kosong
  - [ ] Binary `--version` returns rc==0
  - [ ] Log file bisa ditulis
- **Brainstorming alternative:** saat diminta "notebook GPU", tanyakan dulu:
  - Pip wheel vs prebuilt binary?
  - CUDA runtime via pip (`nvidia-cuda-runtime-cu12`) vs manual search?

## Related
See skill `kaggle-gpu-models` untuk detail teknis V6 CUDA path fix.