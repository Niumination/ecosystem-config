#!/usr/bin/env python3
"""Read-only inspector for 9router provider nodes + connections.

Why this exists: a request is served from the CONNECTION's providerSpecificData,
not from the node row, so both levels must be checked before believing a claim
that "the config was changed". Also surfaces the runtime health fields
(testStatus / errorCode / lastErrorAt / modelLock_<model>) that explain a dead
upstream without touching the network.

Stdlib only (no PyYAML). Credentials are never printed: apiKey / accessToken /
refreshToken / token / key are replaced by <redacted:Nchars>.

Usage:
    python3 inspect_provider_config.py                 # DB only, all rows
    python3 inspect_provider_config.py --provider strata
    python3 inspect_provider_config.py --api           # cross-check live /api/*
Exit code is always 0 unless the DB cannot be opened.
"""

import argparse
import hashlib
import json
import os
import sqlite3
import sys
import urllib.request

HOME = os.path.expanduser("~")
DB = os.path.join(HOME, ".9router", "db", "data.sqlite")
API = "http://127.0.0.1:20128"
SECRET_KEYS = {"apiKey", "api_key", "accessToken", "refreshToken", "token", "key"}
HEALTH_KEYS = ("testStatus", "errorCode", "lastErrorAt", "backoffLevel", "rateLimitedUntil")


def redact(value):
    if isinstance(value, dict):
        return {
            k: (f"<redacted:{len(str(v))}ch>" if k in SECRET_KEYS else redact(v))
            for k, v in value.items()
        }
    if isinstance(value, list):
        return [redact(v) for v in value]
    return value


def parse_blob(raw):
    try:
        return json.loads(raw) if isinstance(raw, str) else raw
    except Exception:
        return {"_unparsed": str(raw)[:200]}


def cli_token():
    mid = open(os.path.join(HOME, ".9router", "machine-id")).read().strip()
    sec = open(os.path.join(HOME, ".9router", "auth", "cli-secret")).read().strip()
    return hashlib.sha256((mid + "9r-cli-auth" + sec).encode()).hexdigest()[:16]


def api_get(path, token):
    req = urllib.request.Request(API + path, headers={"x-9r-cli-token": token})
    with urllib.request.urlopen(req, timeout=15) as resp:
        return json.load(resp)


def dump_rows(title, rows, needle):
    print(f"\n=== {title} ({len(rows)} baris) ===")
    for row in rows:
        blob = parse_blob(row.get("data"))
        label = row.get("name") or row.get("id", "")[:8]
        if needle and needle.lower() not in json.dumps(row).lower():
            continue
        print(f"\n[{row.get('id')}]")
        print(f"  name={label} type={row.get('type')} active={row.get('isActive')} "
              f"priority={row.get('priority')}")
        for key in sorted(blob):
            if key.startswith("modelLock_"):
                print(f"  {key}={blob[key]}")
            elif key in HEALTH_KEYS:
                print(f"  {key}={blob[key]}")
        psd = blob.get("providerSpecificData") or {}
        for key in ("baseUrl", "apiType", "prefix", "nodeName"):
            if key in psd:
                print(f"  providerSpecificData.{key}={psd[key]}")
        extra = {k: v for k, v in blob.items()
                 if k not in HEALTH_KEYS and not k.startswith("modelLock_") and k != "providerSpecificData"}
        print(f"  other={json.dumps(redact(extra), sort_keys=True)}")
        print(f"  createdAt={row.get('createdAt')} updatedAt={row.get('updatedAt')}")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--provider", help="only rows whose JSON mentions this substring")
    ap.add_argument("--api", action="store_true", help="also pull /api/providers + /api/provider-nodes")
    args = ap.parse_args()
    needle = args.provider or ""

    if not os.path.exists(DB):
        print(f"DB tidak ada: {DB}", file=sys.stderr)
        return 1

    con = sqlite3.connect(f"file:{DB}?mode=ro", uri=True)
    con.row_factory = sqlite3.Row
    nodes = [dict(r) for r in con.execute("select * from providerNodes").fetchall()]
    conns = [dict(r) for r in con.execute("select * from providerConnections").fetchall()]
    dump_rows("providerNodes", nodes, needle)
    dump_rows("providerConnections", conns, needle)

    if args.api:
        token = cli_token()
        for path in ("/api/providers", "/api/provider-nodes"):
            try:
                payload = api_get(path, token)
            except Exception as exc:
                print(f"\n=== {path} GAGAL: {exc}")
                continue
            print(f"\n=== {path} (http ok) ===")
            print(json.dumps(redact(payload), indent=1, sort_keys=True)[:4000])
    return 0


if __name__ == "__main__":
    sys.exit(main())
