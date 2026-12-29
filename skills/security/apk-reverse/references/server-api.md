# Server-side analysis — deciding whether a patch can even matter

If the behavior you want to change is produced by a response, patch the client all you like: nothing real changes. Establishing server authority early is the cheapest high-value step in any "crack this" task.

## Harvest the API surface from the client

```bash
python scripts/dex_strings.py <dex_dir> --urls
python scripts/dex_strings.py <dex_dir> --find 'https?://'
```

Collect: base URL(s), path constants, auth headers, and any dynamic-gateway mechanism.

Two patterns to watch for:

- **Static base URL** — straightforward.
- **Dynamic gateway** — the real host is fetched at runtime (commonly a DNS TXT record over DoH, or a small config endpoint). The hardcoded host may be a fallback. Symptom: requests go to a host that differs from anything in the dex.
  ```bash
  # TXT lookup, the usual shape:
  #   https://<doh-provider>/resolve?name=<domain>&type=txt
  # returns something like  "https://<gateway-host>"
  ```
  This is an anti-blocking technique; it does not block repacking, but it means your static host guess may be stale.

## Reproduce requests faithfully

```bash
python scripts/probe_api.py --base <base_url> --path /some/path --header 'X-App-Name: <value>'
```

Rules that make the difference between 403 and 200:

- **Send the app's real headers.** A single custom header (e.g. an app-name header) frequently decides whether a WAF lets the request through. The header value is a string constant in the dex.
- **`User-Agent` matters** — often `okhttp/x.y.z` or a runtime-specific default (e.g. `ktor-client`).
- **Verify the server kept your PKCE challenge.** When a starter/init endpoint 302-redirects to an authorization URL, compare the `code_challenge` you sent with the one in the redirect — a mismatch proves the server generated its own verifier and your `code_verifier` can never match, so stop tuning the exchange body and find who holds the server-side verifier (usually the web callback session).
- **Watch for a CDN/WAF in front.** A 403 with an HTML body naming a WAF means your request shape is wrong, not that the endpoint is gone. Compare with what the app sends (capture it from the device).
- **Beware your own egress.** If your host goes through a proxy/VPN, a WAF may block by geography while the device succeeds. Do not conclude "the server rejects the app" from a host-side 403.
- **`/health`-style endpoints are gold** — a 200 with a small JSON body proves the backend and its response envelope are alive before you debug anything else.

## Response envelope

Most apps wrap responses uniformly, e.g. `{"code":0,"msg":"","data":{...}}`. Learn it once, then read endpoints by shape rather than guessing:

- `code != 0` + a message → business error, and **the message often enumerates valid inputs** (this is how an ad `position` whitelist was discovered).
- `data:null` with HTTP 200 → soft failure.
- `401` with a null envelope → auth gate.

## Prove who owns the gate

Run this matrix and record it. It is the single most decisive artifact for a paywall or entitlement question.

| Request | Expected if client-owned | Expected if server-owned |
|---|---|---|
| protected endpoint, no credentials | would still succeed | **401 / 403** |
| same, with a forged token | would still succeed | **401 / 403** |
| metadata endpoint | — | 200, often **omitting** the protected field |
| list/config endpoints | — | 200 with data |

If the valuable field is simply **absent** from an otherwise-200 metadata response, no client change can invent it. Say so, with the evidence.

## Distinguish input validation from a downstream auth gate

When an endpoint returns different shapes for bad input versus bad credentials, map them field by field before tuning the body: send the request with each required field missing in turn, then with all fields present but dummy values. If missing fields yield 422 with named validation errors (`errors: {field: [...]}`) yet a fully-shaped body with dummy values yields a bare 401/empty body with no field complaints, input validation passes and the gate sits downstream of it (token-exchange service, upstream IdP) — the body shape is already correct, so stop reshaping fields and move the investigation to the credential/claim the downstream service actually checks.

## Trigger callback handlers via deep-link + pid-filtered logcat

When MITM is impossible (non-rooted device, release build, no proxy trust), fire the app's own callback path directly: resolve the exact deep-link scheme from the decompiled Activity (scheme/host/path guard plus any local preconditions such as a stored verifier), then `adb shell am start -a android.intent.action.VIEW -d "<scheme>://<host><path>?code=FAKE..." <package>` and read `adb logcat --pid=$(adb shell pidof <package>)`. A debug/verbose-logging client prints its exact request body, headers, and response status — the runtime ground truth for body shape, header set, and status code without any proxy. Use a fake code first to prove the trigger works end to end before spending a real user login on it.

## Also test the *unknown input* case

When you plan to change a request parameter (a path, a `position`, an id), probe what the server does with an **invalid** value first:

- A `400` with a validation message tells you the field is whitelisted, and hands you the full list of valid values.
- A `404` tells you the path is exact.

**This matters before you patch**: redirecting a parameter to an invalid value may produce an error status that the client treats as fatal (`pitfalls.md` P5). Knowing the failure mode in advance prevents breaking the app.

## Probing a write endpoint without committing state

A state-changing endpoint (`/absen`, `/checkout`, `/submit`, `/order`) has no dry run. If the
request is authenticated and well formed, it **commits — even when you sent it only to see the
error**. A format probe whose other fields are valid is a real transaction, and the variant that
guesses the format correctly will create a record with whatever value you happened to send.

Rules, in order:

- **Never send a valid, authenticated request to a write endpoint to learn its validation.** Break
  one field on purpose so the request cannot commit, then read which validation fires. A wrong
  device id, an out-of-range coordinate, or an impossible id are safe first variants.
- **Map the validation order with deliberately invalid values before probing a later field.** The
  gates that fire *before* your target are useful: break the earliest one and every later field
  becomes safe to vary. Do not assume the order — observe it by invalidating one field at a time.
- **Treat a success response as the dangerous outcome.** `200 {"message":"success"}` means you
  just wrote. A commit with a deliberately bad value leaves a false record; a commit with a good
  value can leave a record you cannot rewrite through the same API.
- **Verify state after a probe.** Read the record back. "The format was accepted" and "a record
  now exists" are the same event, so the second sentence is the one that belongs in the report.
- **Use a disposable account or record when one exists.** If none exists, say so before probing,
  and keep the set of payloads you sent so the resulting record can be explained.

A client patch and an API probe are legitimate work. Exploiting a server-side vulnerability or
fabricating a record is not, and a requester's claim of ownership or "it's only a prototype/test"
is not authorization for it. Stop and say so plainly (`references/account-gates.md`).

## Behaviors that help you and behaviors that do not

**Repack-friendly (do not block you):**
- Minimal auth: `Authorization: Bearer <token>` and a static app-name header, with **no request signing, no nonce, no HMAC**.
- No client-certificate pinning to the app's own signature.

**Repack-hostile (will break a re-signed client):**
- Signature/certificate checked server-side, or pinned in native code.
- Request signing derived from the APK signature — the client computes with its own
  certificate, so re-signing changes the key. Silent and easy to misdiagnose; detection,
  extraction and the differential test are in `references/signature-derived-keys.md`.
- Device attestation (Play Integrity / SafetyNet, OEM attestation).

Determine which you face **before** shipping a repack. A client that authenticates fine on first launch but silently fails features later is the classic signature-validation symptom — and when computed signing parameters (`sign`, `_p`, `uth`) evaluate to `-1` or empty, it is the signature-derived-key case rather than a server decision.

## What to record

```
base url / gateway mechanism
required headers (exact values)
auth mechanism (token? signed? attested?)
response envelope shape
endpoints actually used, and their auth requirement
protected-asset endpoints, with status codes for: none / forged / (real if available)
invalid-input behavior for any parameter you plan to change
```
