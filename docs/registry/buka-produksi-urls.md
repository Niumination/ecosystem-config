# buka-produksi URL registry

Last updated: 2026-12-29
Command: `buka-produksi` (see `scripts/buka-produksi.sh`)

This registry is a launch table, not a health check. Re-probe before calling a URL live. Do not put tokens or credentials here.

## Groups

| Group | Purpose | Default promotion |
|---|---|---|
| `hub` | ecosystem hub, startpages, ASN, stable domain | reference/entry point |
| `demo` | candidate commercial/demo products | needs offer/compliance sign-off |
| `dao` | experimental/direction work | not a demo until direction fix |
| `tools` | internal/work surfaces | no client-facing promotion |
| `vps` | VPS/service page | service/ops, not product demo |

## Registry

| Group | URL | Purpose | Status / notes |
|---|---|---|---|
| hub | https://niumination.github.io/NiuHomePage/ | Niumination home / hub | GitHub Pages; probe before use |
| hub | https://niumination.github.io/zaryu.startpage/ | Startpage (personal) | GitHub Pages |
| hub | https://niumination.github.io/Niu-Startpage/ | Niu Startpage | GitHub Pages |
| hub | https://niumination.github.io/niu-private/ | Niu Kanban / private dashboard | GitHub Pages; verify access expectations |
| hub | https://niumination.github.io/niu-dash/ | NIU DASH / dark nexus | GitHub Pages |
| hub | https://niumination.github.io/Niu-LKH/ | Niu LKH app | GitHub Pages |
| hub | https://abstract.biz.id/ | Abstract sandbox root | Cloudflare/LightVela; 200 checked 2026-12-17 |
| hub | https://www.abstract.biz.id/ | LightVela dashboard | Cloudflare/LightVela; 200 checked |
| hub | https://asn.abstract.biz.id/ | ASN portal | Vercel/Cloudflare; 200 checked |
| hub | https://niumination.web.id/ | Niumination stable hub | Vercel; 200 checked |
| demo | https://townhall-scribe-ember.vercel.app/ | Demo candidate: townhouse/scribe | Vercel; 200 checked |
| demo | https://tedeo-web.vercel.app/ | Demo candidate: Tedeo | Vercel; 200 checked |
| demo | https://sapa-smart-ai.vercel.app/ | Demo candidate: Sapa AI | Vercel; 200 checked |
| demo | https://kelas-hazel.vercel.app/ | Demo candidate: kelas platform | Vercel; 200 checked |
| demo | https://mata.abstract.biz.id/ | MATA watchdog demo | Cloudflare; 200 checked |
| demo | https://cuaca.abstract.biz.id/ | Cuaca / agroclimate demo | Cloudflare/LightVela; 200 checked |
| demo | https://edu.niumination.web.id/ | Education site demo | GitHub Pages/Vercel; probe before use |
| demo | https://kelas.niumination.web.id/ | Class platform demo | 000 (timeout; DNS resolve, koneksi gagal) — probe 29 Des 2026 |
| demo | https://niumination.github.io/SPBE-DevOps-Academy/ | SPBE DevOps Academy demo | GitHub Pages |
| dao | https://dao-playables.vercel.app/ | DAO playables — direction fix required | Vercel; not a demo until direction fix |
| tools | https://oc.niumination.id/ | OpenCode / OC workspace | Cloudflare/Cloudbaik; 200 checked |
| tools | https://elmaus.abstract.biz.id/ | Elmaus work tool | Cloudflare/zb-vela; probe before use |
| tools | https://grid.abstract.biz.id/ | Grid work tool | Cloudflare/zb-vela; probe before use |
| tools | https://oc.abstract.biz.id/ | OC work tool | Cloudflare/zb-vela; probe before use |
| tools | https://zbmaus-mac.abstract.biz.id/ | ZBMaus Mac work tool | Cloudflare/zb-mac; probe before use |
| tools | https://zbmaus.abstract.biz.id/ | ZBMaus / OMB work surface | Cloudflare/zb-vela; 200 checked |
| tools | https://niudrive.abstract.biz.id/login | Niudrive login / work tool | Cloudflare/zb-vela; auth-gated by design |
| vps | https://lightvela.ai/ | LightVela VPS service page | public service page; 200 checked |

## Probe commands

```bash
curl -sS -L -o /dev/null -m 12 -w '%{http_code}\n' "$URL"
```

Do not infer “sellable” from HTTP 200. A live page still needs offer, terms, privacy, support, and owner sign-off.

## Commercial label policy

- Only `demo` group may be treated as candidate commercial products.
- `dao` stays experimental until direction is fixed.
- `tools` are internal/work surfaces; do not promote as client products.
- `vps` is service/ops, not a product demo.
- `hub` is navigation/reference, not a sales page by itself.
