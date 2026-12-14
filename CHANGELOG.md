# Changelog

All notable changes to this project are documented in this file.

Git tags name the GenieACS version the files target. A `-N` suffix marks a later revision of the service files for the same GenieACS version.

## [1.2.16-2] - 2026-12-14

### Added

- `genieacs.target` umbrella systemd target to start, stop, restart, and enable all four GenieACS services together.
- `genieacs.env.example` template with loopback NBI binding by default (`GENIEACS_NBI_INTERFACE=127.0.0.1`), log paths, and instructions for generating `GENIEACS_UI_JWT_SECRET`.
- `genieacs.logrotate` configuration for `/var/log/genieacs/*.log` and `/var/log/genieacs/genieacs-debug.yaml`.
- `[group:genieacs]` in `supervisord.conf` to control all four processes with `supervisorctl <action> genieacs:*`.
- Automated CI workflow (`.github/workflows/ci.yml`) running ShellCheck, `run_with_env.sh` behaviour tests, `systemd-analyze verify`, Supervisor config validation, and `logrotate -d`.
- Repository audit report (`docs/tidy-report.md`) and user verification report (`docs/user-journeys.md`).

### Changed

- Hardened all four systemd units (`genieacs-cwmp.service`, `genieacs-nbi.service`, `genieacs-fs.service`, `genieacs-ui.service`) with `ProtectSystem=strict`, `ProtectHome=true`, `NoNewPrivileges=true`, `PrivateTmp=true`, `PrivateDevices=true`, `ProtectControlGroups=true`, `ProtectKernelTunables=true`, `ProtectKernelModules=true`, `ProtectKernelLogs=true`, `LockPersonality=true`, `RestrictSUIDSGID=true`, and an empty `CapabilityBoundingSet=`.
- Configured systemd units with `Restart=on-failure`, `RestartSec=5s`, `LimitNOFILE=65536`, `TimeoutStopSec=30`, `LogsDirectory=genieacs`, `WorkingDirectory=/opt/genieacs`, `Group=genieacs`, `After=network-online.target mongod.service`, `Wants=network-online.target`, `PartOf=genieacs.target`, and `WantedBy=multi-user.target genieacs.target`.
- Hardened `run_with_env.sh` with `set -euo pipefail`, argument and file readability checks, proper quoting, and `exec "$@"` so signals reach the child process directly.
- Improved `supervisord.conf` with per-program `user=genieacs`, `redirect_stderr=true`, log rotation limits, `startsecs=5`, `startretries=3`, `stopwaitsecs=30`, `stopasgroup=true`, and `killasgroup=true`.

## [1.2.16-1] - 2026-09-30

### Fixed

- Fixed `genieacs-fs.service` so `ExecStart` runs `/opt/genieacs/bin/genieacs-fs` instead of `/opt/genieacs/bin/genieacs-cwmp`.

### Added

- Documentation site built with Zensical and published to GitHub Pages.

## [1.2.13] to [1.2.16]

- Service files targeting GenieACS 1.2.13 through 1.2.16. In these tags `genieacs-fs.service` ran `genieacs-cwmp` by mistake, which was fixed in `1.2.16-1`.

## [1.2.8]

- Service files targeting GenieACS 1.2.8.

## [1.2.0]

- Initial service files targeting GenieACS 1.2.0-beta.
