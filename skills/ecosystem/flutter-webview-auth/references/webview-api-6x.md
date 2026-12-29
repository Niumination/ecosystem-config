# flutter_inappwebview 6.1.5 — WebView Auth API Cheat Sheet

Concrete signatures for adding SSO/OAuth WebView login in Flutter. Source of truth: pinned package at `~/.pub-cache/hosted/pub.dev/flutter_inappwebview-6.1.5/`.

## InAppWebView widget
- Type: `StatefulWidget`. State class is private (`_InAppWebViewState`) — cannot be used as a GlobalKey type argument.
- `initialSettings`: `InAppWebViewSettings(useShouldOverrideUrlLoading: bool?, useOnLoadResource: bool?)`. NO `useOnLoadResourceWithCustomScheme`.
- `initialUrlRequest`: `URLRequest(url: WebUri(...))`.
- `onWebViewCreated`: `void Function(InAppWebViewController controller)?`
- `onLoadStart` / `onLoadStop`: `void Function(InAppWebViewController controller, WebUri? url)?`
- `onReceivedError`: `void Function(InAppWebViewController controller, WebResourceRequest request, WebResourceError error)?`
- `onCloseWindow`: `void Function(InAppWebViewController controller)?` (not `onClose`).

## Controller
- `evaluateJavascript({required String source, ContentWorld? contentWorld})` → `Future<dynamic>`. Source is JS text; prefix style follows plugin docs — treat `source` as the JS expression.

## Avoid
- `onNavigationResponse`, `NavigationResponse.url`, `NavigationResponse.statusCode`, `NavigationDecision`, `ActivityResult`, `onClose`, `useOnLoadResourceWithCustomScheme` — do not exist in 6.1.5.

## Token capture recipe
1. onLoadStop receives final `WebUri? url`.
2. If url lacks token, evaluate: `controller.evaluateJavascript(source: "window.location.href")`.
3. Extract: query params `access_token`/`token`/`id_token` OR fragment after `#` carrying `access_token` (Keycloak implicit flow).
4. On token: pop route, call API login with `installation_id` + `device_id` + `Bearer <token>`.

## System-browser SSO (provider completes login in an external browser)
- Open: `InAppBrowser.openWithSystemBrowser(url: WebUri(authorizeUrl))` — on Android this fires `Intent ACTION_VIEW` with `Browser.EXTRA_APPLICATION_ID`, excluding the current app so the loop cannot return to itself.
- Deep link: register the provider's custom scheme in `AndroidManifest.xml` (`<data android:scheme=... android:host=... android:path=.../>`), activity `launchMode singleTop` plus an `onNewIntent` handler that stores the callback URL and emits an event to Dart.
- PKCE: native `createLogin` generates 64 random bytes → Base64 `verifier`, stores it encrypted (Android Keystore, AES/GCM), and returns the SHA-256 Base64 `challenge`; Flutter appends the challenge to the authorize URL. Native `takeCallback` returns the one-shot `{url, verifier}`, enforces a short expiry from login start, then deletes the stored callback.
- Exchange: POST the callback URL + verifier to the API SSO login endpoint; the returned token goes to the normal token store.
