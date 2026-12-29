---
name: web-dashboard-maintenance
description: "Maintenance patterns for unified dashboards (Mission Control) using template-based generation."
---

# Web UI & Dashboard Integration Pitfalls

This skill captures non-obvious patterns for maintaining unified dashboards (like Mission Control) where JS is generated from Python/f-strings or HTML template literals.

## Troubleshooting Patterns

- **IIFE Template Integration**: When injecting UI components or JS functions into a unified HTML dashboard, always define functions inside the main IIFE to maintain scope access (PAGES, mount, etc.). Avoid injecting functions between the IIFE closing (`}());`) and the end of the script block, as this breaks scope and access to state objects.
- **Backtick Escaping**: When building strings for `innerHTML` using template literals, especially inside Python f-strings or dynamically generated JS, ensure that nested expressions and backticks are properly balanced. Even-numbered backticks are mandatory; if they become odd-numbered, check for missing/extra closings before `join('')` or `map()`.
- **API Response Sync**: When adding new router endpoints (e.g., `audit.py`), always update the corresponding frontend JS parser (e.g., `app.js` or `build_unified.py` logic) to match the new response schema. Missing properties (like `memory.percent` or `cost.breakdown`) cause runtime `TypeError: Cannot read properties of undefined` in the UI. Always probe existing schema with `curl` before and after updating the backend.
- **Embed data for file:// use**: a static dashboard opened directly from disk (`file://`) cannot `fetch()` a sibling `data.json` — CORS blocks it and the page renders empty with no visible error. Embed the dataset as a JSON blob (`const J = {...}`) generated from the JSON source of truth, so the file works from disk and over HTTP alike; keep the `.json` as the editable source and re-embed on update.
- **Prove render, not just serving**: HTTP 200 on a static page proves the server works, not that the page draws. Capture a headless-Chrome `--screenshot` and read it (vision) for populated stats/tables/charts before claiming done — an empty render with 200s everywhere is the characteristic failure.
- **Order dashboard sections by review priority**: headless/CLI screenshot captures (and quick human scans) show the top of the page — place the newest or most decision-relevant section high, pushing stable reference material (provenance, methodology, limits) below. A correct section positioned under the fold reads as missing in every screenshot review.

## Derived portals from private repos

- **Pattern**: private source repo → generated sanitized `data.json` → static site on your own subdomain, kept current by a post-commit sync+deploy hook that always exits 0 (never block a commit on a deploy). Full pattern — seed files, guard-before-write, allowlist document publishing, and hook interpreter portability (optional deps must degrade, not hard-fail): see `references/derived-portal-sync.md`.