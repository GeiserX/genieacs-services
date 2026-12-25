---
title: "Systemd sandboxing, Supervisord groups, and run_with_env.sh"
description: "Line-by-line breakdown of systemd hardening directives, KillMode, LimitNOFILE, Supervisord log rotation and process groups, and exec in run_with_env.sh."
---

# How it works

GenieACS runs as four independent Node.js services that share one MongoDB database. `genieacs-cwmp` talks TR-069 to devices, `genieacs-nbi` serves the REST API, `genieacs-fs` serves firmware and config files, and `genieacs-ui` serves the web interface. Each starts one primary process that forks workers, one per CPU core by default. This repository controls how those four services start, stay sandboxed, and recover.

## The systemd units

The four units build on GenieACS's [installation guide](https://docs.genieacs.com/en/latest/installation-guide.html) with hardening, automatic restarts, ordering, and an umbrella target.

| Line | Here | GenieACS's guide |
|---|---|---|
| `ExecStart` | `/opt/genieacs/bin/genieacs-<service>` | `/usr/bin/genieacs-<service>` |
| `After` | `network-online.target mongod.service` | `network.target` |
| `KillMode` | `process` (with `TimeoutStopSec=30`) | not set (`control-group`) |
| `Restart` | `on-failure` (`RestartSec=5s`) | not set |
| `LimitNOFILE` | `65536` | not set |
| Sandboxing | `ProtectSystem=strict`, `NoNewPrivileges=true`, `PrivateTmp=true`, `ProtectHome=true`, empty `CapabilityBoundingSet=` | not set |
| Group target | `PartOf=genieacs.target` | not set |

What each section does:

- `After=network-online.target mongod.service` and `Wants=network-online.target` wait for the network to come up and for a local `mongod.service` if installed. Because `mongod.service` is only in `After=`, remote MongoDB installs still start without error.
- `PartOf=genieacs.target` links stopping and restarting `genieacs.target` to all four services.
- `User=genieacs` and `Group=genieacs` run each service without root privileges.
- `LogsDirectory=genieacs` creates `/var/log/genieacs` owned by `genieacs:genieacs` and makes it writable even under `ProtectSystem=strict`.
- `EnvironmentFile=/opt/genieacs/genieacs.env` loads settings before systemd switches to `genieacs`.
- `KillMode=process` and `TimeoutStopSec=30` send the stop signal to the primary process so it shuts down its workers cleanly.
- `Restart=on-failure` and `RestartSec=5s` restart a service that exits with a non-zero status.
- `LimitNOFILE=65536` raises the open file descriptor limit for deployments with many concurrent CPE connections.
- Hardening directives (`NoNewPrivileges=true`, `PrivateTmp=true`, `PrivateDevices=true`, `ProtectSystem=strict`, `ProtectHome=true`, `ProtectControlGroups=true`, `ProtectKernelTunables=true`, `ProtectKernelModules=true`, `ProtectKernelLogs=true`, `LockPersonality=true`, `RestrictSUIDSGID=true`, `CapabilityBoundingSet=`) restrict filesystem, kernel, and privilege access without blocking Node.js V8 JIT execution.
- `WantedBy=multi-user.target genieacs.target` starts the services at boot whether you enable them individually or through `genieacs.target`.

## The Supervisord config

`supervisord.conf` supports both standalone container use and system Supervisord drop-in use. Its `[supervisord]` section sets `user=genieacs` and `nodaemon=true`, plus bounded log rotation for Supervisord itself. `[group:genieacs]` groups all four programs so `supervisorctl restart genieacs:*` restarts them together.

Each `[program:...]` section sets `user=genieacs`, `autostart=true`, `autorestart=true`, `startsecs=5`, `startretries=3`, `stopsignal=TERM`, `stopwaitsecs=30`, `stopasgroup=true`, and `killasgroup=true`. It uses `redirect_stderr=true` with a single `stdout_logfile` (50 MB max, 5 backups) instead of writing stdout and stderr to the same path from two file handles.

[genieacs-container](https://github.com/GeiserX/genieacs-container) runs `supervisord -c` on this file alone. Under a distribution's Supervisord, strip the `[supervisord]` section first as shown in [Usage](usage.md#under-the-system-supervisord).

## run_with_env.sh

`run_with_env.sh` runs with `set -euo pipefail`. It checks the argument count, verifies that the env file exists and is readable, sources the file under `allexport`, and calls `exec "$@"`. Using `exec "$@"` preserves arguments with spaces and hands process control directly to GenieACS so `SIGTERM` reaches it without a lingering shell wrapper.
