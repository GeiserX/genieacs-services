# User journeys report

Date: 2026-12-14
Repository: `GeiserX/genieacs-services`
Environment: Throwaway Ubuntu 24.04 Linux container (`systemd`, Supervisor 4.2.5, `logrotate` 3.21.0, `shellcheck` 0.9.0, Python 3.12)

## Surfaces and personas

| Surface | Entry point | Origin |
|---|---|---|
| Systemd units and target | `genieacs-*.service`, `genieacs.target` | `README.md`, `docs/getting-started.md` |
| Environment template | `genieacs.env.example` | `README.md`, `docs/getting-started.md`, `docs/configuration.md` |
| Log rotation | `genieacs.logrotate` | `docs/getting-started.md`, `docs/usage.md` |
| Supervisord (standalone) | `supervisord -c supervisord.conf` | `docs/usage.md` |
| Supervisord (system drop-in) | `/etc/supervisor/conf.d/genieacs.conf` | `docs/usage.md` |
| Env wrapper script | `run_with_env.sh <env-file> <command> [args...]` | `docs/usage.md` |
| Documentation site | `zensical build --clean --strict` + `site-check.py` | `.github/workflows/docs.yml` |

Persona: fresh self-hosting Linux administrator installing GenieACS on Ubuntu 24.04 without containers.

## Journey outcomes

| Journey | Surface | Outcome | Date | Evidence |
|---|---|---|---|---|
| Lint `run_with_env.sh` | Shell script | Done | 2026-12-14 | `shellcheck -S warning run_with_env.sh` exited 0 with no warnings. |
| Run `run_with_env.sh` with valid env and spaced args | Shell script | Done | 2026-12-14 | Output matched `127.0.0.1\|two words` as `genieacs` user, exit 0. |
| Run `run_with_env.sh` with missing env file | Shell script | Done | 2026-12-14 | Exited 1 with `Error: environment file not found: /nonexistent.env`. |
| Run `run_with_env.sh` with unreadable env file | Shell script | Done | 2026-12-14 | Exited 1 with `Error: environment file is not readable: /tmp/rootonly.env`. |
| Run `run_with_env.sh` with missing command arg | Shell script | Done | 2026-12-14 | Exited 2 with `Usage: run_with_env.sh <env-file> <command> [args...]`. |
| Verify systemd units and `genieacs.target` | Systemd | Done | 2026-12-14 | `systemd-analyze verify` exited 0 on all four `.service` files and `genieacs.target` with no warnings. |
| Run standalone `supervisord -c supervisord.conf` | Supervisord | Done | 2026-12-14 | Dropped to uid `genieacs`, all 4 processes entered `RUNNING` after 5s, wrote `/var/log/genieacs/genieacs-*.log`, and exited 0 on `SIGTERM`. |
| Run system Supervisord drop-in with `run_with_env.sh` | Supervisord | Done | 2026-12-14 | `supervisorctl status` showed all 4 `genieacs:genieacs-*` `RUNNING` as `genieacs` with `GENIEACS_NBI_INTERFACE=127.0.0.1`. `supervisorctl restart genieacs:*` restarted all 4 cleanly. |
| Validate `genieacs.logrotate` | Logrotate | Done | 2026-12-14 | `logrotate -d /etc/logrotate.d/genieacs` exited 0 and matched all logs under `/var/log/genieacs/`. |

## Findings

- **Fixed in this run:**
  - Old `run_with_env.sh` failed ShellCheck (`SC2124`, `SC1090`, `SC2086`), broke on arguments containing spaces, gave no clear error on missing env files, and did not use `exec`. Fixed and verified in Ubuntu 24.04 container.
  - Old `supervisord.conf` pointed both `stdout_logfile` and `stderr_logfile` to the same file path, had no `[group:genieacs]`, and lacked per-program `user=genieacs` and stop timeouts. Fixed and verified in both standalone and drop-in modes.
  - Old systemd units lacked sandboxing, `Restart=on-failure`, `LimitNOFILE=65536`, `mongod.service` ordering, and an umbrella target. Fixed and verified with `systemd-analyze verify`.
- **Open findings:** none.

## Unverified areas

- Live boot of systemd PID 1 with real GenieACS 1.2.16 Node.js processes and MongoDB 8.0 was not run in the container. The container verified unit syntax with `systemd-analyze verify` and ran live Supervisor management against stub binaries.

## What held

- Standalone `supervisord -c supervisord.conf` compatibility for `genieacs-container` worked without changes to its invocation.
- Stripping `[supervisord]` with `awk` for `/etc/supervisor/conf.d/genieacs.conf` avoided the `PermissionError` on `/var/log/supervisor/supervisord.log`.
- `LogsDirectory=genieacs` paired cleanly with `ProtectSystem=strict` in `systemd-analyze verify`.

## What an agent cannot judge

- How clear the installation flow feels to a first-time TR-069 operator on a live production server.
- Long-term log volume and memory behaviour under thousands of real CPE devices.

## Feedback from your own walk

Tell us where you paused, guessed, waited, or saw a result you did not trust by opening an [issue](https://github.com/GeiserX/genieacs-services/issues).
