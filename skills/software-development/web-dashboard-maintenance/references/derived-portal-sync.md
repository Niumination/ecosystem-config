# Derived Portal from a Private Repo (sanitized sync pattern)

When a private/sensitive source repo needs a public-facing status portal
(work log, agenda, materials) on your own subdomain, never serve the repo
itself. Generate a sanitized `data.json`, render it with a static site, and
let a post-commit hook keep both in sync.

## Shape

- Source repo (private) holds the truth in small seed files: a work-items
  CSV (`tanggal,judul,kategori,status,ringkasan`), an agenda CSV, a status
  JSON for score-like figures. Titles/summaries are curated one-liners —
  the portal never reads document bodies for the listing.
- Sync script builds `data.json` **in memory**, guard-scans the serialized
  payload (18-digit ID pattern, token/key patterns), and only then writes.
  A guard hit aborts with exit 2 and writes nothing — partial publishes are
  worse than stale ones.
- Site is static vanilla HTML/CSS/JS, no CDN, no build step. It `fetch`es
  `data.json` and renders sections (stats, upcoming agenda, score cards,
  item list). Deploy via CLI (`vercel link --project <name>` +
  `vercel deploy --prod`); a GitHub connection for the portal repo is not
  required, which also keeps repo-freeze rules out of it. Custom subdomain:
  see the vercel-domain-pointing skill (record-based subdomain, verify
  attached+verified).

## Auto-update loop

- `.githooks/post-commit` in the source repo runs `sync --deploy` and
  **always exits 0** — a deploy failure must never block or fail a commit;
  print a one-line summary instead. The hook source also lives versioned
  under `scripts/hooks/` in the source repo.
- Adding work afterwards = one CSV row + one commit in the source repo.
  The hook regenerates and redeploys. Nothing else to remember.

## Publishing documents ("materials" section)

- Allowlist CSV (`berkas,judul,kategori,tanggal`); the script refuses
  anything outside `docs/`, `inbox/`, `output/` roots, non-`.md`/`.pdf`
  formats, absolute paths, or `..` segments.
- Markdown → standalone HTML page (title, date/category meta, back-link,
  inline CSS, tables extension on). PDF → copied as-is. Generated files go
  to a `bahan/` dir that the sync wipes and regenerates each run — never
  hand-edit generated output.
- Scan each Markdown source with the same sensitives guard *before*
  converting; an abort discards the whole run, not just the one file.
- Join docs to work items by normalized title (case-insensitive) so an item
  gains a "view material" link automatically when its doc is published.

## Hook portability pitfall

Hook scripts run under whatever `python3` the committing shell resolves —
often the system python, which may lack venv packages (e.g.
`python-markdown`). Optional imports in sync/hook scripts must degrade
gracefully (e.g. fall back to escaped `<pre>` rendering), never hard-fail
the sync because a nice-to-have library is absent in one interpreter.

## Verification

- After deploy: `curl` the subdomain root (200), `data.json`
  (`generated_at` advanced), and every published page (200 + expected
  `<title>`); confirm the new section exists in served HTML.
- Prove the loop once end-to-end (manual sync --deploy, then a real commit
  letting the hook fire) and watch `generated_at` advance twice.
