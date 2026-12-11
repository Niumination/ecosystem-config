# Ecosystem desired state

This directory is the canonical desired state for Niumination. It is versioned
in the `Niumination/ecosystem-config` repository.

Rules:

- `ecosystem.yaml` is an index. Device, service, domain, and backup details live
  in the referenced files under `devices/`, `services/`, `domains/`, and
  `backups/`.
- The root is generated from the referenced files by
  `scripts/validate-ecosystem.py`; it does not duplicate their content.
- Secrets are never committed. Use vault references, for example
  `vault:hermes/<key-name>`. Do not put passwords, tokens, API keys, cookies, or
  private keys in these YAML files.
- `status` values are: `draft`, `active`, `decommission-pending`,
  `archived`, `unverified`, or `out-of-scope`.
- A change must be validated with the validator and applied to one device at a
  time, with a dry run and a rollback path. No blind bulk apply.
- Backups and restore evidence are recorded here by ID; the actual archive stays
  in the approved backup location. Never delete a backup before the restore
  proof and explicit approval.
