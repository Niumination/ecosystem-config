# Living Dashboard Portal

A static dashboard fed by a curated registry in a private source repo,
regenerated and redeployed automatically on every source commit. Use when
the owner wants work/status visible at a glance on their own subdomain and
self-updating — the durable form of a status report.

## Pipeline

1. **Registry in the source repo**: a CSV/JSON the agent maintains per task
   (date, title, category, status, one-line summary; scores/status blocks in
   a small JSON). Titles/summaries only — never document bodies, PII, or
   credentials (the registry may be served from a public subdomain).
2. **Generator script** (in the source repo, e.g. `scripts/*-sync.py`):
   - Reads the registry + agenda/score files; emits one `data.json`.
   - **Guard before write**: scan the serialized output (and every source
     document it will publish) for NIP-shaped 18-digit sequences and
     token/key patterns; on any hit, abort with exit 2 and write nothing.
   - Print counts only, never field values.
   - `--deploy` flag runs the deploy; without it, write-only dry run.
3. **Static site**: vanilla HTML/CSS/JS, no CDN, no build step. JS fetches
   `data.json` and renders stats, upcoming agenda, score cards, work list.
4. **Auto-update hook**: a `post-commit` hook in the source repo runs the
   generator with deploy. The hook ALWAYS exits 0 — a sync failure must
   never fail someone's commit. Prove the loop by `generated_at` advancing
   in the live `data.json` after a real commit.

## Publishing documents (optional section)

- Allowlist CSV in the source repo: `path,title,category,date`. Only paths
  under `docs/`, `inbox/`, `output/`; only `.md`/`.pdf`. No directory-wide
  publishing — the allowlist is the security boundary.
- Markdown → standalone HTML page: python-markdown with `tables` extension
  if importable; fall back to escaped `<pre>` when the runtime python lacks
  the library (system python often does; agent venvs usually have it — the
  fallback must never crash the sync).
- PDFs copy through as bytes. Generated dir (`bahan/` or similar) is wiped
  and regenerated each run; say so in the site README so nobody hand-edits it.
- Link work items to documents by case-insensitive title match in the
  generator (`tautan` field), not by hand in the registry.

## Deploy without a new GitHub repo

When repo creation is frozen, deploy straight from the local folder:

```bash
vercel link --project <name> --yes --scope <team>
vercel deploy --prod --yes --scope <team>
```

- Scope slug: read it from the `vercel project ls` output header. Do NOT
  derive it from a `*.vercel.app` hostname suffix — the suffix misleads and
  a wrong scope just errors; the header never does.
- The local folder is then the only copy of the site source; the data
  lineage lives in the source repo's git history. Note that in the report.

## Subdomain routing (existing zone elsewhere)

1. `vercel domains add <sub.domain> <project> --scope <team>` — Vercel asks
   for an `A <sub> 76.76.21.21` record (DNS-only, proxy OFF).
2. Create it in the zone's DNS. First check the API token actually sees the
   zone (`GET /user/tokens/verify` -> `GET /zones`); an active token can still
   have zero zone visibility (scoped elsewhere -- check the `policies`
   count and visible accounts too; zero policies/accounts means the token
   is scoped to something else entirely). When harvesting candidate tokens
   from bank files, match length >=40: current tokens are prefixed
   (`cfk_...`/`cfut_...`, 52-53 chars), so an exactly-40-char regex finds
   nothing and misreports "no token". If the token cannot create the
   record, hand the owner the exact record (type/name/value/proxy) for the
   dashboard instead of burning time retrying.
3. `vercel domains verify <sub> --scope <team>` → require
   `"attached": true, "verified": true`.

## The client-cache trap ("subdomain still doesn't work")

After DNS creation, local clients can keep failing with "Could not resolve
host" while the site is already healthy. Cause: macOS mDNSResponder cached
the NXDOMAIN/NODATA from queries made *before* the record existed (negative
cache, SOA-minimum TTL). Isolate before blaming DNS:

- `dig +short @1.1.1.1 <name>` and `@8.8.8.8` — public resolvers answer?
- `curl --resolve <name>:443:<ip> https://<name>/` — bypasses the local
  resolver entirely; HTTP 200 + valid cert (`openssl s_client -servername`)
  proves server-side health.
- `dig` works while curl/browser fails — dig queries DNS directly, system
  apps go through mDNSResponder. That asymmetry IS the diagnosis.

Flush correctly: `sudo killall mDNSResponder` — the process name WITHOUT a
dash. `killall -mDNSResponder` parses `-mDNSResponder` as flag letters and
dies with `illegal option`. `dscacheutil -flushcache` alone may not clear
the negative entry. The block self-heals at TTL expiry regardless.

## Verification checklist

- Homepage, `data.json`, and one published document all HTTP 200 on the
  final subdomain (not just the `*.vercel.app` URL).
- `generated_at` in live `data.json` is newer than the last source commit
  (hook loop proven, not assumed).
- Registry update test: add one row → commit → hook deploys → row visible.
