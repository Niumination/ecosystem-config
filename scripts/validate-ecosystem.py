#!/usr/bin/env python3
# Validate Niumination ecosystem desired-state index and referenced YAML files.
# Dependency-light: uses yq for YAML and jsonschema for the root index. Applies nothing.
from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CONFIG = ROOT / "config"
SCHEMA = CONFIG / "schema" / "ecosystem.schema.json"
INDEX = CONFIG / "ecosystem.yaml"

SECRET_KEYS = {
    "password",
    "passwd",
    "token",
    "access_token",
    "refresh_token",
    "api_key",
    "apikey",
    "secret",
    "private_key",
    "client_secret",
}


def run_yq(path: Path) -> dict:
    proc = subprocess.run(
        ["yq", "-o=json", ".", str(path)],
        check=True,
        capture_output=True,
        text=True,
    )
    return json.loads(proc.stdout)


def check_no_secret_values(value, path: str = "$") -> None:
    if isinstance(value, dict):
        for key, child in value.items():
            if key.lower() in SECRET_KEYS and child not in (None, "", [], {}):
                raise ValueError(f"secret-looking value at {path}.{key}; use a vault reference")
            check_no_secret_values(child, f"{path}.{key}")
    elif isinstance(value, list):
        for i, child in enumerate(value):
            check_no_secret_values(child, f"{path}[{i}]")


def main() -> int:
    try:
        schema = json.loads(SCHEMA.read_text())
        index = run_yq(INDEX)
    except Exception as exc:
        print(f"FAIL: cannot read index/schema: {exc}")
        return 1

    try:
        import jsonschema

        jsonschema.validate(index, schema)
    except Exception as exc:
        print(f"FAIL: index schema: {exc}")
        return 1

    try:
        check_no_secret_values(index)
    except ValueError as exc:
        print(f"FAIL: {exc}")
        return 1

    items = []
    for section in ("devices", "services", "domains", "backups"):
        for ref in index.get(section, []):
            items.append((section, ref["id"], CONFIG / ref["file"]))

    seen = {}
    for section, ident, path in items:
        resolved = path.resolve()
        if CONFIG.resolve() not in resolved.parents:
            print(f"FAIL: {section} {ident}: path escapes config/: {path}")
            return 1
        if not path.is_file():
            print(f"FAIL: {section} {ident}: missing file {path}")
            return 1
        try:
            data = run_yq(path)
        except Exception as exc:
            print(f"FAIL: {section} {ident}: YAML parse: {exc}")
            return 1
        if not isinstance(data, dict):
            print(f"FAIL: {section} {ident}: top-level must be a mapping")
            return 1
        if data.get("id") != ident:
            print(f"FAIL: {section} {ident}: file id is {data.get('id')!r}")
            return 1
        key = (section, ident)
        if key in seen:
            print(f"FAIL: duplicate {section} id {ident} in {seen[key]} and {path}")
            return 1
        seen[key] = str(path)
        try:
            check_no_secret_values(data)
        except ValueError as exc:
            print(f"FAIL: {section} {ident}: {exc}")
            return 1

    device_ids = {x["id"] for x in index["devices"]}
    service_ids = {x["id"] for x in index["services"]}
    domain_ids = {x["id"] for x in index["domains"]}
    backup_ids = {x["id"] for x in index["backups"]}

    service_devices = {}
    for ref in index["services"]:
        data = run_yq(CONFIG / ref["file"])
        if "device" in data:
            service_devices[ref["id"]] = data["device"]
    for ident, device in service_devices.items():
        if device not in device_ids:
            print(f"FAIL: service {ident}: unknown device {device!r}")
            return 1

    domain_service = {}
    for ref in index["domains"]:
        data = run_yq(CONFIG / ref["file"])
        if "service" in data:
            domain_service[ref["id"]] = data["service"]
    for ident, service in domain_service.items():
        if service not in service_ids:
            print(f"FAIL: domain {ident}: unknown service {service!r}")
            return 1

    backup_devices = {}
    for ref in index["backups"]:
        data = run_yq(CONFIG / ref["file"])
        if "device" in data:
            backup_devices[ref["id"]] = data["device"]
    for ident, device in backup_devices.items():
        if device not in device_ids:
            print(f"FAIL: backup {ident}: unknown device {device!r}")
            return 1

    print(f"OK: {len(index['devices'])} devices, {len(index['services'])} services, "
          f"{len(index['domains'])} domains, {len(index['backups'])} backups")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
