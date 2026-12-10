# Vercel + Three.js Deployment Reference

## Working Deployment Pattern

For Three.js/Vite apps on Vercel via Composio:

```bash
# 1. Build deterministically
cd /path/to/project
npm run build

# 2. Package ALL emitted assets (root-relative paths, exclude binaries, read text as raw UTF-8)
python3 - << 'PY'
import json, os, base64
files = []
for root, dirs, names in os.walk('dist'):
    for n in names:
        if n.endswith(('.glb', '.bin', '.png', '.jpg')):  # binaries: serve via CDN, not the payload
            continue
        p = os.path.join(root, n)
        rel = os.path.relpath(p, 'dist')  # NEVER 'dist/' + rel — wrong prefix causes root 404
        files.append({'file': rel, 'data': open(p, encoding='utf-8').read()})
payload = {'name': 'project-name', 'target': 'production', 'files': files}
with open('/tmp/vercel_payload.json', 'w') as f:
    json.dump(payload, f, separators=(',', ':'))
PY

# 3. Deploy
composio execute VERCEL_CREATE_NEW_DEPLOYMENT --data @/tmp/vercel_payload.json --skip-connection-check
```

## Code Splitting Configuration

```js
// vite.config.js
export default defineConfig({
  build: {
    outDir: 'dist',
    rollupOptions: {
      output: {
        manualChunks: {
          'three-core': ['three'],
          'three-controls': ['three/addons/controls/OrbitControls.js'],
          'three-loaders': ['three/addons/loaders/GLTFLoader.js', 'three/addons/math/MeshSurfaceSampler.js']
        }
      }
    }
  }
});
```

## Dynamic Import Pattern for Heavy Loaders

```js
// Instead of static imports for heavy addons:
// import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
// import { MeshSurfaceSampler } from 'three/addons/math/MeshSurfaceSampler.js';

// Use dynamic imports:
export async function sampleHeadPoints(modelUrl, count) {
  const [{ GLTFLoader }, { MeshSurfaceSampler }] = await Promise.all([
    import('three/addons/loaders/GLTFLoader.js'),
    import('three/addons/math/MeshSurfaceSampler.js')
  ]);
  // ... rest of logic
}
```

## Verification

- Vercel deployment READY via API does NOT guarantee public HTML access; SSO/protection may still return HTTP 302.
- Poll `VERCEL_GET_DEPLOYMENTS` for state — a QUEUED deploy can take minutes; its URL meanwhile 404s or serves the old bundle.
- Then verify content: fetch the page and grep for an app-specific marker (e.g. `loading-text`), and fetch the actual asset filenames the HTML references.
- Quick tunnel URLs are ephemeral; restart the tunnel service after backend changes and fetch the fresh URL from `journalctl -u <tunnel-service>`.
- Always verify localhost first, then tunnel, then Vercel URL separately.

## Pitfalls

- **Do not continue sending old single-bundle asset names after code splitting.** Vite will emit new chunk filenames on each build; always upload every file from `dist/`.
- **Large inline JSON payloads may exceed CLI argument limits.** Use `--data @file` for Composio Vercel deployments.
- **Named tunnel creation is not reliably headless.** When blocked by auth/cert requirements, fall back to remote-managed tunnel creation in the dashboard instead of looping on local CLI auth.
- **Composio Vercel projects list can desync.** `VERCEL_GET_PROJECTS` may return empty while `VERCEL_GET_DEPLOYMENTS` with a known project ID still works. Use the known project ID from session context when the list is empty.
- **Upload paths must be root-relative to dist/, never prefixed with the dist directory.** Files uploaded as `dist/index.html` serve at `/dist/index.html` (root returns 404) — compute paths with `os.path.relpath(p, 'dist')`.
- **Exclude binary/model assets from the payload and read text as raw UTF-8.** A walk that includes an 8 MB `.glb` pushes the payload past Composio's upload limit (HTTP 413), and the Composio schema rejects an `encoding` field — the `{file, data}` pair with raw text is the only accepted shape.
- **Poll `VERCEL_GET_DEPLOYMENTS` for state, not the URL.** A QUEUED deployment can sit for minutes before BUILDING/READY while the URL still serves the previous production bundle or a 404; a new URL returning 404 usually means the deploy is still propagating, not a failed upload.
- **Vercel build failures surface as a 'Deployment has failed' Next.js error page (HTTP 200).** If the fetched HTML contains `loading-text` zero times, check `readyState`/`readySubstate` via `VERCEL_GET_DEPLOYMENT` with `idOrUrl` (the `id` key is rejected) before debugging the app itself.
