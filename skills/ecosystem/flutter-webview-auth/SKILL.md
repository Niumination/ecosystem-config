---
name: flutter-webview-auth
description: Use when adding Flutter WebView SSO/OAuth login flows.
version: 1.0.0
author: Afrizal Munthe (Niumination)
license: Niumination-Internal
metadata:
  hermes:
    tags:
      - flutter
      - webview
      - sso
      - oauth
      - mobile
      - auth
    related_skills: []
---

# Flutter WebView Auth

## When to Use

Class of work: adding or repairing SSO/OAuth login in a Flutter mobile app — in-app WebView OR system-browser flow — then handing the captured token to the API client.

Prefer the system-browser flow (`InAppBrowser.openWithSystemBrowser`) when the provider's own app completes login in an external browser AND the code exchange is stateless. When the token/code exchange requires the browser session cookie (fresh valid PKCE pair still returns an empty 401 via API), run the whole flow inside an in-app WebView and intercept the custom-scheme callback with `shouldOverrideUrlLoading` so the exchange happens in the same cookie session.

## Procedure
1. Verify the real SSO vehicle before writing code: run `adb shell dumpsys package <provider-pkg>` and look for VIEW/BROWSABLE deep-link schemes, then decompile the provider APK (callback handler in `MainActivity`, `strings` for the sso endpoint). If login completes in the system browser with a custom-scheme callback, build the system-browser flow — do not iterate in-app WebView settings.
2. Pin the plugin version in pubspec (`flutter_inappwebview: ^6.1.5` resolves to 6.1.5). Do not mix API eras across plugin versions.
3. Read the pinned package source before writing any callback: `~/.pub-cache/hosted/pub.dev/flutter_inappwebview-<ver>/lib/...`.
4. Write callbacks against that version's signatures (see references/webview-api-6x.md).
5. Capture the token per flow: in-app WebView — onLoadStop plus controller.evaluateJavascript(source: ...), supporting fragment (`#access_token=`) and query (`?access_token=`) extraction (Keycloak implicit flow redirects via fragment); system-browser — register the deep-link intent-filter, generate a PKCE verifier/challenge pair, open the authorize URL with `InAppBrowser.openWithSystemBrowser`, take the one-shot callback, and exchange `{callbackUrl, verifier}` at the API login endpoint.
6. Hand off: call the API login endpoint with installation_id + device_id + Bearer token.
7. Run `flutter analyze` and require zero errors before `flutter build apk --release`.
8. Android Gradle release build needs `JAVA_HOME=/usr/local/Cellar/openjdk@21/21.0.12.1` and `PATH=$JAVA_HOME/bin:$PATH` prepended; without it Gradle fails with `Unable to locate a Java Runtime`.

## Pitfalls
- An app where the user reads its own logcat on-screen output back to you (deep-link `code:`, state errors) is a self-report, not evidence: capture it yourself with pid-filtered logcat plus screencap+vision before interpreting the result, because retried taps silently invalidate the reading (a stale error from the previous tap looks like the current tap's result).
- InAppWebView is a StatefulWidget; its State class is private. Never use InAppWebViewState as a GlobalKey type argument.
- Callback shapes in this plugin version are void functions, not Futures: onLoadStart/onLoadStop/onReceivedError/onCloseWindow take `void Function(InAppWebViewController, ...)`. Do not await them.
- InAppWebViewSettings exposes `useShouldOverrideUrlLoading` and `useOnLoadResource` only; it has no `useOnLoadResourceWithCustomScheme`.
- `controller.evaluateJavascript` takes named params: `{required String source, ContentWorld? contentWorld}`. Not positional.
- No `NavigationDecision`, no `ActivityResult`, no `onClose` exist in this version; use `onCloseWindow`.
- NavigationResponse has no public `url`/`statusCode` getters; avoid onNavigationResponse unless required.
- InAppWebViewSettings has no `backgroundColor` field; background comes from `transparentBackground` (default false) plus the surrounding Scaffold background. Do not pass a nonexistent `backgroundColor`.
- A black InAppWebView screen is not by itself proof the plugin is misconfigured; confirm navigation actually starts via `onLoadStart`/`onLoadStop` events (add prints, watch device logs) before iterating WebView settings.
- If the provider's SSO completes in the system browser, in-app token extraction is dead code: no `onLoadStop` ever fires. Adopt `openWithSystemBrowser` plus a deep-link callback instead of tuning WebView settings.
- When both system-browser and in-app WebView exchanges of a valid self-minted code fail identically, probe whether the server even honors your challenge: send a starter request with a known `code_challenge`, then read the `code_challenge` on the redirected authorize URL — if it differs, the server discards client challenges and mints its own PKCE pair server-side, so no client-held verifier can ever exchange the code. Re-probe with a logged-in session cookie to confirm the rotation is unconditional. Stop iterating request shapes and treat code exchange as server-or-sibling-app-only; route to the backend for the registered client pair or a supported mobile flow.
- PKCE callbacks are one-shot with a short expiry (ten minutes from observed pattern); consume the callback once and fail closed with a re-login prompt on expiry.
- A callback code minted by another app's challenge (sibling app, shared scheme) is unusable: the verifier belongs to the challenge creator, so exchanging it with your verifier always fails. Detect the missing/stale verifier and show a plain-language message naming the correct entry point instead of a state error.
- Persist the PKCE verifier before opening the system browser and reload it on callback: the OS may destroy or recreate the activity while the browser is in the foreground, so an in-memory verifier can be missing even when the returned code is valid. Use secure storage, and clear the stored verifier after a successful exchange so a stale verifier never pairs with a fresh code.
- When a valid code from your own PKCE pair still exchanges to an unauthenticated response, stop iterating request shapes: the backend is likely binding the code to the browser session that minted it, and a stateless API replay has no such session. Move the login into an in-app WebView (intercept the custom-scheme callback via `shouldOverrideUrlLoading`, enable `javaScriptEnabled` + `thirdPartyCookiesEnabled`) so mint and exchange share one cookie session. If the in-app WebView exchange fails with the identical empty response, stop iterating client shapes entirely: treat it as a server-side gate (account/installation not enabled) and route to the backend admin — no header, body, or User-Agent variant will unbind it.
- In MainActivity, buffer the deep-link code until the MethodChannel exists and clear the consumed intent data: onNewIntent can arrive before configureFlutterEngine, and onResume can otherwise redeliver the same callback.
- Probe `/.well-known/openid-configuration` for the real authorization/token endpoints before guessing authorize paths — a guessed path 404s while the real flow lives elsewhere.
- Fire the app's own callback path with a synthetic deep-link (`adb shell am start -a android.intent.action.VIEW -d "<scheme>://<host>?code=FAKE" <pkg>`) and read the exact exchange request body from pid-filtered logcat: the fake code 401s as expected, but the logged body/headers are ground-truth evidence of the request shape without spending a real login. The native handler may silently drop the callback unless a verifier or login session is already stored — run one real login first, otherwise no exchange fires and the silence misleads.
- Treat `Invalid parameter: redirect_uri` as a server-registration fact, not a guessable value: stop brute-forcing client_id/redirect_uri combos and ask the backend for the registered pair plus PKCE params.
- Never plan to read another app's session files: release (non-debuggable) builds deny `run-as` and `/data/data` access, and Keystore-encrypted prefs are unreadable without root. Prove debuggability first; otherwise pivot to traffic capture.
- Capture a fired deep-link Intent from `adb logcat` (`ActivityTaskManager START u0 ... dat=<scheme>://...`), not by polling `dumpsys activity activities`: a resumed activity no longer shows its `dat=` extras, so polling records nothing. The logcat URI may be truncated — treat it as proof of the route, then get the full callback from proxy capture.
- `strings` on a Flutter `libapp.so` (Dart AOT) yields endpoint paths and channel names, never the full authorize URL — the URL is assembled at runtime. Treat strings as leads, then confirm the live shape via proxy capture before coding against it.
- Capture the live SSO flow with mitmproxy (Mac LAN IP + port, phone WiFi proxy manual, install CA) and a filter script logging only target domains: it yields the real realm, client_id, PKCE challenge, authorize params, and the exact custom-scheme callback shape — evidence guessing cannot produce. Always log the User-Agent and full request headers in the capture script: without UA you cannot later tell app traffic from browser traffic when the server routes them differently.
- Dio API traffic bypasses the phone WiFi proxy (own HTTP stack, not system proxy): run mitmproxy capture verification with a marker request in the SAME session before the login attempt, and log exchange request/response app-side via a temporary Dio interceptor or on-screen debug text (status + raw body) instead of expecting the proxy to show them.
- When capture yields zero app traffic after a successful-looking proxy setup, re-check the Mac LAN IP first (DHCP changes it) and confirm the mitmproxy process is still alive with the filter script loaded — a restarted or script-less process logs nothing and mimics certificate pinning.
- When HTTPS through the proxy fails while plain HTTP flows, read mitmproxy's own log before touching the setup: `Client TLS handshake failed ... does not trust the proxy's certificate` means the proxy is healthy and the client rejects the CA — fix trust on the client (install CA, debug twin trusting user CAs), never rebuild the proxy. A host `curl` failing with `SSL certificate problem` against the same proxy is the same verdict, not proof the proxy is broken.
- When the backend answers malformed-token probes with an empty message and HTTP 200, stop guessing parameter names: capture one genuine success request via proxy and replay its shape instead of brute-forcing blind.
- Deliver the mitmproxy CA to the phone over the LAN, never via chat attachment: chat/media delivery of the `.cer` fails to download on-device — serve it from the Mac (`python -m http.server <port>`, file at `~/.mitmproxy/mitmproxy-ca-cert.cer`) and open `http://<mac-lan-ip>:<port>/mitmproxy-ca-cert.cer` in the phone browser, then install as a CA certificate. Re-check the Mac LAN IP first (DHCP changes it).
- Re-check the Mac LAN IP (`ipconfig getifaddr en0`) every time a phone-proxy capture yields zero traffic: DHCP renews change the IP and silently break the phone's proxy target — fix the IP before blaming the phone setup.
- A phone on cellular data with the Mac tethered to the phone's hotspot cannot be intercepted: the phone must join a network routed through the Mac (shared WiFi, manual proxy to the Mac's current LAN IP). Confirm the route with a plain-HTTP probe through the proxy before spending the login attempt — zero tunnelled requests means broken routing, not a quiet app.
- Never use `grep -E`/`rg` for custom-scheme URI patterns in dumpsys output: ripgrep aborts with `unknown encoding` on those patterns and the capture file stays empty. Parse with `python3 -c` + `re` or the `search_files` tool instead.
- Never rely on Chrome Android history for redirect URLs: Chrome hides server-side (302/meta-refresh) redirects, so a custom-scheme callback never appears there. Capture the callback from proxy logs or logcat instead.
- Distinguish web-session login from app-callback flow with a private/incognito window: an existing browser session redirects to the web dashboard while a fresh challenge round-trips to the custom scheme. If the scheme callback only fires from the app, the verifier lives app-side and the captured code is single-use — plan the exchange accordingly.
- Treat a 422 naming device binding (`device_id`/`installation_id` already bound to another device) as a server-side admin gate, not a client bug: stop iterating the client and route to the backend admin for a device reset — no request shape change can unbind an account the server pinned elsewhere.
- When code exchange fails opaquely, isolate the credential from the exchange with a Keycloak password grant (`grant_type=password`, `client_id=admin-cli`, user NIP+password): a returned JWT proves the account and password are valid, so the failure sits in the backend's code/token exchange rather than in credentials or request shape — stop retesting passwords and route to the backend.
- When reconstructing a sibling-client SSO flow, freeze the production app before experimenting: each login from a different app variant can re-pin the account to a new device ID, locking every variant out — one login per variant max, and an imminent real-world task (e.g. attendance) means restoring the production app immediately instead of finishing the experiment.
- When the reconstructed app's own `installation_id`/`device_id` is always rejected, check whether the original app inherits it from a sibling app: search the decompiled APK for `resolveContentProvider` + `checkSignatures` + a custom `SHARE_*` permission guarding a `readInstallation`-style call. That ID is minted by the sibling, shared only with same-signature callers — a rebuild with a different package/signature can never obtain it, so stop trying to forge or guess the value and route to registration/reset instead.
- When the server pins an account to a device ID, find how the original app mints that ID before forging anything: read the exact key/value from a debuggable twin via `run-as <pkg> cat shared_prefs/...xml`, and check decompiled source for `Uuid.v4` versus `ANDROID_ID`. A per-install random UUID (one prefs key, fresh value per install) means two app variants on one phone are two different devices to the server, and no rebuild can ever present the production value without root — stop guessing IDs, route to backend reset, then log in ONLY via the new app so the binding lands on it.
- Check applicationId uniqueness before installing any recon/debug build on a phone that holds production apps (`grep applicationId android/app/build.gradle*`, `adb shell pm list packages | grep <name>`): an identical applicationId silently overwrites the production app and its data on install, with no warning.
- When the app does not trust user CAs (release build whose `network_security_config` lists only `system` anchors), repack a parallel debug twin for proxy capture instead of touching the original install: `apktool d`, add `<certificates src="user" />` to `res/xml/network_security_config.xml`, set `android:debuggable="true"` plus `android:extractNativeLibs="true"`, rename the manifest `package` so it installs alongside the original, `apktool b`, align with the real `zipalign -p 4` from `android-commandlinetools/build-tools` (hand-rolled ZIP writers corrupt the archive and fail install with -124), then sign with `apksigner` using `--ks-pass pass:<pw>` syntax — signing with `jarsigner` after alignment breaks it. The twin keeps the original session intact while its traffic flows through mitmproxy. When you own the Flutter source, prefer a debug build with user-CA trust over repacking: add `res/xml/network_security_config.xml` trusting `system` + `user` anchors, set `android:networkSecurityConfig` on `<application>`, `flutter build apk --debug` — same proxy visibility without the alignment/signing risk.

## Verification
- `flutter analyze` must report zero errors before attempting an APK build.
- After build, install via ADB and exercise the SSO login flow on the target device.
- When ADB is connected, capture the exact failure yourself with screencap plus vision_analyze and package-scoped logcat; do not ask the user to transcribe on-screen error text.
- When login fails with no error message, screenshot-verify credential placement before blaming the server — a value pasted into the wrong field (NIP in the password box) fails silently with no error text, and only the frame shows it.
- Device-proof the SSO screen after any WebView change: relaunch via `adb shell am start -n <pkg>/.MainActivity`, capture with `adb shell screencap -p /sdcard/<shot>.png && adb pull /sdcard/<shot>.png <local>`, inspect via `vision_analyze`, tap SSO with `adb shell input tap <x> <y>`.
