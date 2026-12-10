# Compose Build & Request-Pipeline Debugging

Topical depth for `self-hosted-service-upgrades` when a pull+rebuild fails at build time or a multi-stage request endpoint misbehaves.

## pip install fails: "No matching distribution found for X~=Y"

Native/compiled Python packages publish wheels per Python ABI (cp39/cp310/cp311/cp312) and platform (manylinux/macos). A base image on a newer Python may have no wheel even though the package exists.

Procedure:
1. Read the failing requirement and its version constraint from the build log.
2. Query available wheels: `curl -s https://pypi.org/pypi/<pkg>/<version>/json | python3 -c "import json,sys; [print(f['filename']) for f in json.load(sys.stdin)['urls']]"`. Query the whole package index for all versions if needed: `/pypi/<pkg>/json`.
3. If the base image's ABI/platform has no wheel, pin the Dockerfile base to a Python version that does (e.g. `FROM python:3.11-slim` instead of `3.12-slim`). This is a local Dockerfile edit — preserve it across pulls like other local customizations.
4. Rebuild and confirm the image actually changed (not a cached layer), then check the interpreter version inside the container (`docker exec <svc> python3 --version`).

Concrete case: `piper-tts` requires `piper-phonemize~=1.1.0`, which has manylinux wheels for cp39/310/311 but no cp312 Linux wheel (cp312 exists for macOS only). Pinning to Python 3.11 resolves it.

## Bind-mount source directory is root-owned

A host directory that a container has written to can become root-owned on the host. A helper script writing there fails with `Permission denied`. Check `ls -ld <dir>`; when root-owned, write the file with `sudo -n curl -o <dir>/<file> <url>` (or `sudo -n cp`), then verify size and that the container can see it at its mount path. Do not retry as the unprivileged user.

## Container networking: localhost is the container

- An env value like `http://127.0.0.1:4096` inside a container points to the container, not the host.
- To reach a host service use `host.docker.internal` (add `extra_hosts: ["host.docker.internal:host-gateway"]` on Linux) or the bridge gateway IP (`ip -4 addr show docker0`), AND the host service must bind `0.0.0.0`, not `127.0.0.1` — a loopback-only host listener refuses connections from the bridge.
- Confirm reachability from inside the container (`docker exec <svc> ...`) before changing app config; a passing host-side curl does not prove the container can reach it.

## Isolate a multi-stage request pipeline

When an endpoint chains stages (upload -> ASR -> agent -> TTS), a 500 names only the stage that threw. Inject a no-op for downstream stages to confirm upstream health:
- For an audio/agent endpoint, call it with a trivial echo/no-op agent parameter; a 200 with a real artifact proves upload/ASR/TTS are healthy and localizes the fault to the agent adapter.
- Read the traceback's deepest app frame (`File "/app/app/...", line N, in ...`) to identify the throwing layer before touching config. A traceback naming an upstream dependency is not automatically the bug the user reported.

## Verify the artifact, not just the status code

A degraded fallback returns 200 too. Define a quality metric and check it:
- Audio: `ls -la <out>` and `ffprobe -v error -show_entries format=duration,size ...`; a real synthesized clip is orders of magnitude larger and seconds long versus a sub-second fallback tone.
- Confirm the intended backend actually ran by checking logs for the absence of fallback warnings.
- When the user's stated criterion is a status code (e.g. `probe:___`), lead with that exact line, then the artifact evidence, then any caveat.
