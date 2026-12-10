# Google / YouTube OAuth specifics

Topical depth for the `self-hosted-oauth` procedure. Keep secrets out of this file — it holds only public API facts and costs.

## Consent & token lifetime
- Consent app in **Testing**: refresh tokens expire after ~7 days → recurring jobs break silently. Publish to **Production** for a non-expiring refresh token.
- External/test users must be added while in Testing if publishing is gated behind verification.

## Scopes (request all at consent time)
- `https://www.googleapis.com/auth/youtube` — general channel/video access.
- `https://www.googleapis.com/auth/youtube.force-ssl` — required for comment operations; without it `commentThreads` / comment inserts return 403 `insufficientPermissions`.
- Editing scopes later forces every user to re-authorize.

## Redirect URI & certificate
- Google matches the redirect URI exactly, including no trailing slash.
- With Cloudflare Universal SSL, a wildcard `*.example.com` cert covers only one label. `yt.example.com` works; `yt.maus.example.com` fails the TLS handshake. Choose the one-level host as the redirect URI.
- Put the callback service behind the existing Cloudflare tunnel rather than exposing a public IP/port.

## Quota costs (default 10,000 units/day, resets daily)
- Read operations (`channels.list`, `videos.list`, `commentThreads.list`): ~1 unit.
- `comments.insert` (reply): ~50 units.
- `search.list`: ~100 units — cache video/playlist IDs instead of searching repeatedly.
- Video upload: ~1600 units — do not upload on a tight schedule.
- Design routines to store IDs, batch replies, and avoid `search.list` in loops.

## Verification before reporting done
- `channels.list part=snippet mine=true` resolves the expected channel.
- `commentThreads` returns 200 (proves `force-ssl` is live).
- End-to-end: grep the sudo journal from the real task workspace for the helper command the bot actually issued.
