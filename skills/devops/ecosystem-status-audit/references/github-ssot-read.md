# Reading the SSOT from GitHub (owning machine offline)

## Prefer a local clone
If a clone already exists on the auditing host, it is faster and carries history:

```bash
git -C ~/niumination/<repo> remote -v
git -C ~/niumination/<repo> pull --ff-only        # make sure you read current state
git -C ~/niumination/<repo> log --oneline -5
git -C ~/niumination/<repo> status --short
```

Reading the working tree beats the API for anything large — and a dirty tree tells you the previous session left work uncommitted.

## Token handling
Parse per line; never `source` an env file that may hold a value with spaces:

```bash
TOK=$(grep -m1 '^GITHUB_TOKEN=' ~/.hermes/.env | cut -d= -f2-)
```

## List paths, then fetch blobs
```bash
curl -s -H "Authorization: Bearer $TOK" \
  "https://api.github.com/repos/<org>/<repo>/git/trees/HEAD?recursive=1" \
| python3 -c "
import json,sys
for x in json.load(sys.stdin)['tree']:
    p = x['path']
    if x['type']=='blob' and any(k in p.lower() for k in ['status','orchestrat','roadmap']):
        print(p)
"
```

Use `HEAD` rather than the default branch name — it resolves on whatever branch is checked out and avoids a second metadata call.

## When `contents/<path>` 404s for a path the tree listed
Fall back to the tree entry's blob sha:

```bash
SHA=$(curl -s -H "Authorization: Bearer $TOK" \
  "https://api.github.com/repos/<org>/<repo>/git/trees/HEAD?recursive=1" \
| python3 -c "
import json,sys
for x in json.load(sys.stdin)['tree']:
    if x['path'].endswith('<file>.md'): print(x['sha'])
")
curl -s -H "Authorization: Bearer $TOK" \
  "https://api.github.com/repos/<org>/<repo>/git/blobs/$SHA" \
| python3 -c "import json,sys,base64; print(base64.b64decode(json.load(sys.stdin)['content']).decode())"
```

Paths with non-ASCII segments, files that only exist on a non-default branch, and repo/branch renames are the usual causes of the 404.

## Per-file commit history tells you which state a doc describes
```bash
curl -s -H "Authorization: Bearer $TOK" \
  "https://api.github.com/repos/<org>/<repo>/commits?path=<path>&per_page=5" \
| python3 -c "
import json,sys
for c in json.load(sys.stdin): print(' ', c['commit']['author']['date'][:10], c['sha'][:7], c['commit']['message'].split(chr(10))[0][:80])
"
```

A doc header saying "audit terakhir: <date>" plus this history = the exact state it describes. Anything time-sensitive (job counts, endpoint status, versions) must be re-measured live rather than carried forward.

## Large responses
Page with `?per_page=100` and follow `Link` headers, or filter server-side by path keywords in the tree call. Do not `head -c` a JSON body before parsing.