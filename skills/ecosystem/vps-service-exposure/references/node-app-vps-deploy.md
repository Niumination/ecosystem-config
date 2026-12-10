# Native Node+MySQL app deployment on a small VPS (no Docker)

Docker adds ~300 MB+ of images; on a 50 GB disk already near 80%, prefer a native stack when the app is simple (one Node backend + one static/preview frontend + MySQL).

## Procedure
1. **Database**: `sudo apt-get install -y mariadb-server` (lighter than MySQL on small VPS), `sudo systemctl enable --now mariadb`, create DB + a dedicated user. MariaDB root uses unix_socket auth, so Prisma/Node can't use root — always create an app user (`CREATE USER 'app'@'localhost' IDENTIFIED BY '<pw>'; GRANT ALL ON <db>.* TO 'app'@'localhost';`).
2. **Backend**: `npm install`, `npx prisma generate && npx prisma migrate deploy` (deploy — not dev — in production). Check `package.json` `"main"` for the real entry (often `dist/server.js`, not `dist/index.js`) before writing the service unit.
3. **Frontend**: build with production env (`VITE_API_URL` in `.env.production`) — rebuild AFTER writing the env, otherwise the bundle ships localhost URLs.
4. **Secrets**: generate `secrets.token_urlsafe(48)` for JWT/encryption keys, write `.env` with chmod 600 immediately, never print values.
5. **Systemd user units**: `ExecStart=/usr/local/bin/node dist/server.js` — check `which node` and hard-code the same interpreter used for the build; the unit's default PATH may resolve to an older system Node. Restart with `systemctl --user daemon-reload && restart`, verify `is-active` + a curl to a known endpoint (401 on an auth endpoint = healthy; 000 = not listening).
6. **Exposure**: add ingress to the remote-managed tunnel config + DNS CNAME (see SKILL.md pitfalls), then verify from outside with curl before reporting success.

## Pitfalls
- **ESM-only dependencies crash CommonJS builds** (`ERR_REQUIRE_ESM` on require of e.g. archiver v8): the build (tsc) succeeds but runtime dies on start. When a dependency bumps to an ESM-only major and the app is CJS, pin back to the last CJS major (`npm install pkg@^7`) instead of converting the codebase.
- **Never expose the frontend dev server in production** — `vite preview --host 127.0.0.1 --port <port>` serving `dist/` is enough behind a tunnel and binds loopback by design.
- **Verify regression-free exposure**: after adding new hostnames to tunnel ingress, curl an OLD hostname too — a replace-style ingress edit that drops an existing route takes a live service down.
