# Container-VPS systemd deviations (reference)

On containerized VPS hosts (e.g. LXC-style), systemd `--user` units reject some sandbox
directives with exit `218/CAPABILITIES`. Bisect one directive per throwaway unit
(`ExecStart=/usr/bin/true`) to isolate offenders — do not assume groups.

## Directives known to fail (status 218) on such hosts

- `PrivateDevices=true`
- `ProtectClock=true`
- `ProtectKernelModules=true`
- `ProtectKernelLogs=true`
- `CapabilityBoundingSet=` (empty value — dropping capabilities is itself a capability op)

## Directives verified to pass

- `NoNewPrivileges=true`, `PrivateTmp=true`, `ProtectSystem=strict`, `ProtectHome=read-only`
- `ProtectProc=invisible`, `RestrictSUIDSGID=true`, `RestrictRealtime=true`, `RestrictNamespaces=true`
- `LockPersonality=true`, `MemoryDenyWriteExecute=true`, `SystemCallArchitectures=native`
- `RestrictAddressFamilies=...`, `ProtectKernelTunables=true`, `ProtectControlGroups=true`, `ProtectHostname=true`
- `AmbientCapabilities=` (empty), `UMask=0077`

## Notes

- `systemd-analyze security --offline` scores a user unit as if it were a root system service;
  verify actual restriction via `/proc/<pid>/status` (`CapEff`, `NoNewPrivs`) on the live process instead.
- Record every dropped directive as a local-deviation commit and report it upstream for adoption.
