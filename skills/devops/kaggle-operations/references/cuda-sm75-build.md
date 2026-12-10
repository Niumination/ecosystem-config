# Building a llama.cpp CUDA binary for T4 (sm_75) on Kaggle

Use when a GGUF serving notebook shows GPU 0.00% / ~1 tok/s / Cloudflare 524 on a T4,
or whenever no prebuilt CUDA binary supports the target arch.

## 1. Prove the binary is the problem (before touching the notebook)
- `logs` show model loaded and server healthy but `nvidia-smi` idle → CPU fallback.
- Scan embedded archs in the shipped `libggml-cuda.so`:
  ```python
  import re
  data = open('libggml-cuda.so','rb').read()
  print(sorted(set(x.decode() for x in re.findall(rb'sm_(\d+[a-z]?)', data))))
  print(sorted(set(x.decode() for x in re.findall(rb'compute_(\d+)', data))))
  ```
- `sm_75` / `compute_75` absent = cannot run on T4. PTX only JITs FORWARD; it never
  downgrades to an older SM. Official ggml-org releases ship compute_120 (Blackwell),
  hybridgroup/llama-cpp-builder ships compute_90 (Hopper); third-party HF builds for
  sm_75 tend to be far older than the arch the model needs. Absence of a usable prebuilt
  is the normal case, not an anomaly.
- Check the release manifest before downloading blindly: `releases/download/<tag>/<tag>.json`
  lists every asset + sha256; verify sha256 after download.

## 2. Compile inside a GPU-enabled Kaggle kernel
CPU-only Kaggle images have no `nvcc`; `cmake -DGGML_CUDA=ON` fails at configure, so the
builder kernel MUST have `enable_gpu: true` (it consumes a GPU slot for the whole compile,
and the queue can hold it for an hour+).

```python
# 1 env probe (assert nvcc BEFORE cloning)
import shutil, subprocess
assert shutil.which('nvcc') or __import__('os').path.exists('/usr/local/cuda/bin/nvcc')

# 2 clone pinned tag (depth 1 — full history breaks the version script)
subprocess.run('git clone --depth 1 --branch <tag> https://github.com/ggml-org/llama.cpp', shell=True, check=True)

# 3 configure — tee FULL log, never slice the tail, never assert before dumping it.
# GGML_CUDA_NO_VMM=ON: cmake links CUDA::cuda_driver (libcuda.so) which FindCUDAToolkit
# cannot locate in Kaggle's container (only libcuda.so.1 exists, no dev symlink). WITHOUT
# the flag configure fails at ggml/src/ggml-cuda/CMakeLists.txt:180 target_link_libraries
# with 'Generating done' but 'Generate step failed'. WITH the flag, row/tensor split is
# disabled at runtime ('device CUDA0 does not support split buffers') — only layer split works.
# If multi-GPU TENSOR split is required, instead: create the dev symlink before cmake
# (`ln -sf /usr/lib/x86_64-linux-gnu/libcuda.so.1 /usr/lib/x86_64-linux-gnu/libcuda.so`
# guarded by a glob check) and DROP the flag; T4 (sm_75) supports VMM.
subprocess.run('cmake -S llama.cpp -B build -DGGML_CUDA=ON -DCMAKE_CUDA_ARCHITECTURES=75 '
               '-DGGML_CUDA_NO_VMM=ON -DLLAMA_CURL=OFF -DCMAKE_BUILD_TYPE=Release '
               '2>&1 | tee /kaggle/working/cmake-config.log', shell=True)

# 4 build (~60-90 min on a Kaggle GPU box; CPU sits at nproc-1 × 100% and output grows
# to ~900 MB of intermediate objects — that is healthy, not stuck)
subprocess.run('cmake --build build --config Release -j$(nproc) --target llama-server 2>&1 | tail -40', shell=True)
```

Then assert `sm_75` is present in `build/**/libggml-cuda.so` before packaging.

## 3. Package + publish as a dataset
- Copy `build/bin/llama-server` + every `lib*.so*` from the build tree, plus the cudart libs
  from the official `cudart-llama-<tag>-bin-ubuntu-cuda-*.tar.gz` asset, plus a
  `build_info.json` recording build/tag/arch. `chmod 755` the binary.
- Verify locally with `ldd llama-server | grep -c 'not found'` → must be 0.
- Upload with `kaggle datasets version` (or `create`) and point the serving notebook's
  `dataset_sources` at it; the serving notebook only needs `-ngl 99` and the correct
  `LD_LIBRARY_PATH`.
- After the user's interactive build run finishes, verify the RESULT independently before
deploying: pull `build_info.json` and `libggml-cuda.so` from the dataset and re-run the
arch scan on the downloaded `.so` — the compiled lib is ~85 MB (vs ~230 MB Blackwell
prebuilt) and must contain `sm_75`. Trust this byte-level check, not the build log or
build_info text, since the notebook's assert cell is the only in-run guard.

## 4. Pitfalls that cost a full cycle each
- **Slicing the configure output to `[-600:]`** hides the `CMake Error` line — capture to a
  file and grep it (`CMake Error`, `Configuring incomplete`).
- **`--no-run` discipline**: the builder push itself must never be allowed to run from the
  agent; the user presses Run All.
- **Don't download into `/tmp` on the VPS** — systemd-tmpfiles-clean deletes it mid-task;
  use `~/.hermes/cache/scratch/`.
- **`kaggle kernels output` CLI can hang** — use the REST endpoint with the access token and
  read the `log` list of `{'stream_name','data'}` entries instead.
