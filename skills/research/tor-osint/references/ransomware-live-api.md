# ransomware.live API — concrete notes

Free, no authentication. Rate limit: 1 request/min per endpoint — sleep
between calls or the tracker throttles.

## Endpoints

- `GET /v2/recentvictims` — latest victims across all countries (~100 KB).
- `GET /v2/countryvictims/{CC}` — full victim list for an ISO country code
  (e.g. `ID`); use this instead of trusting front-page country counts,
  which show only a partial/current slice.
- `GET /v2/groupvictims/{group}` — full victim list for one gang
  (e.g. `akira`, `play`, `ransomhub`, `qilin`, `rhysida`; ~0.3–1.8 MB).
  Filter `country=='ID'` client-side; a zero ID count in a large set
  is a real negative, not a missing page.

## Victim record keys

- `discovered`, `published`, `attackdate` (ISO timestamps; slice `[:10]`
  for the date).
- `group_name`, `post_title`, `activity`, `country`, `website`.
- `description` — free-text disclosure note (often names the compromised
  record types + a publication deadline). Present only with owner approval.
- `post_url` — the per-victim `.onion` claim URL. Note the key is
  `post_url`, not `claim_url`/`url` — check keys before assuming absence.
- `data_size`, `ransom` — present only on some records.

## Gotchas

- Absent keys are normal (e.g. ~4 in 5 records carry a URL, fewer carry
  `data_size`) — count presence before reporting coverage.
- Responses are large JSON arrays (~100+ KB); save to a file and parse
  offline rather than reading inline.
- To report 'no new ID victims', pair the country endpoint against the
  dashboard titles with a loose substring check first — strict
  whole-title equality hides matches over trivial wording differences
  and fabricates 'new' victims.