# "User still sees old UI" triage — 9Drive (PWA, vite-plugin-pwa autoUpdate)

Work top-down; stop when a step proves the server is fine. Every step must produce a
byte-level or DOM-level artifact — 'I restarted it' is not proof.

1. **Server side first.** Compare md5 of live-served `assets/index-*.css/js` (curl via
   domain) against `dist/`. Also check `curl -s https://niudrive.abstract.biz.id/sw.js`
   precache list for old hashes. If served HTML still references old asset hashes after a
   rebuild, the SOURCE files are stale — that's the repo-sync truncation problem, not caching.
2. **Service.** `vite preview` reads dist only at startup — every rebuild needs
   `systemctl --user restart niudrive-frontend`.
3. **Token verification.** Grep the BUILT css for the new `--color-*` values. Computed-style
   probes on dynamically-created elements in a headless browser are unreliable proof (a
   throwaway `div` with the class returns `rgb(0,0,0)` when the utility was purged or when
   the probe runs before stylesheets load) — grep the built CSS instead.
4. **Prove the PROTECTED pages, not just the login page.** A login screen changes so little
   (
   accent colour on one button) that 'looks the same' is a plausible honest report. Register
   a throwaway audit user (`POST /auth/register` with `name`/`email`/`password`), then in a
   fresh browser tab set the session directly and load `/all-files`:

   ```js
   localStorage.setItem('9drive.accessToken', '<token>')
   localStorage.setItem('9drive.user', JSON.stringify({id:'audit',name:'Audit',email:'<email>'}))
   // keys per src/lib/auth.ts: 9drive.accessToken / 9drive.refreshToken / 9drive.user
   ```

   ```js
   [...document.querySelectorAll('*')].filter(el => {
     const cs = getComputedStyle(el)
     return cs.color === 'rgb(37, 99, 235)' || cs.backgroundColor === 'rgb(37, 99, 235)'
   }).length   // must be 0 after a brand remap
   ```

   Never type a real user's password to get in, and delete the audit user afterwards.
5. **Client last** (only after 1–4 pass). Give the user the decisive test first: open the
   site in an **incognito/private window**. Incognito bypasses every service worker and
   cache in their profile in one step, so a correct incognito render ends the investigation
   immediately. Then: hard-refresh (Ctrl/Cmd+Shift+R), fully close and reopen a standalone
   PWA window, or DevTools → Clear site data + close the tab and reopen in a NEW tab.

Client-side traps worth naming to the user:

- **Standalone PWA has its own storage** separate from browser tabs — Clear site data in a
  normal tab does not touch the installed app. Close the app fully; if it still shows old
  UI, remove and reinstall it.
- **Clearing site data with the tab still open** lets the running service worker re-register
  and resurrect the old precache. Clear, close, reopen fresh.
- The SW serves the old precache for 1–2 reloads even with `autoUpdate` +
  `cleanupOutdatedCaches` — one hard refresh is often not enough on first rollout.

Known limitation: if the user reports the old look persists after a verified server-side
clean state (including a correct incognito render) the remaining cause is on their device
(a second origin/bookmark, a network or corporate cache, an installed PWA instance) — hand
them the checklist instead of re-auditing the server. Ask for a screenshot from incognito
before spending more time server-side.
