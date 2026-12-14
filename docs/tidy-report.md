# Tidy report

Date: 2026-12-14
Repository: `GeiserX/genieacs-services`
Branch: `feat/harden-services-and-ci`
Target release: `1.2.16-2`

## Coverage

### Repository map

- `genieacs-cwmp.service`, `genieacs-nbi.service`, `genieacs-fs.service`, `genieacs-ui.service`: systemd units for the four GenieACS processes.
- `genieacs.target`: umbrella systemd target added to manage all four units together.
- `genieacs.env.example`: template environment file added with safe defaults.
- `genieacs.logrotate`: logrotate configuration added for `/var/log/genieacs/`.
- `supervisord.conf`: standalone and drop-in-ready Supervisord config.
- `run_with_env.sh`: bash wrapper that exports an environment file and `exec`s a command.
- `.github/workflows/ci.yml`: automated CI validation workflow added by this sweep.
- `.github/workflows/docs.yml`, `.github/scripts/site-check.py`, `zensical.toml`, `docs/*`: Zensical documentation site and checks.

### Out of scope

- `.beads/*` and managed Beads blocks in `CLAUDE.md` and `AGENTS.md` (owned by the Beads issue tracker).
- `.github/scripts/site-check.py` (shared docs template script with `# fmt: off`).
- `docs/images/*`, `docs/stylesheets/theme.css`, `overrides/main.html` (visual theme assets).
- `docs/tools.md` (referral links page).

### Audit lenses run

- Security: systemd sandboxing (`ProtectSystem=strict`, `NoNewPrivileges=true`, `PrivateTmp=true`, `ProtectHome=true`, empty `CapabilityBoundingSet=`), loopback NBI binding in `genieacs.env.example`, no hardcoded JWT secret, and safe quoting in `run_with_env.sh`.
- Correctness: `run_with_env.sh` word-splitting (`CMD=${@:2}`), missing `exec "$@"` preventing `SIGTERM` delivery, duplicate `stdout_logfile` and `stderr_logfile` handles in `supervisord.conf`, missing trailing newlines on `.service` files, and missing `Restart=on-failure` and `LimitNOFILE=65536`.
- Error handling: `run_with_env.sh` lacked argument count checks and file existence or readability checks.
- Build, CI, and config: no CI workflow existed to validate systemd units, `supervisord.conf`, `run_with_env.sh`, or `logrotate`.
- Docs and repo hygiene: refreshed all living docs, added `CHANGELOG.md`, updated `CLAUDE.md` and `AGENTS.md`, and excluded report files from Zensical site nav in `zensical.toml`.

## Guards added and red proofs

| Guard | Location | Red proof |
|---|---|---|
| ShellCheck on `run_with_env.sh` | `.github/workflows/ci.yml` | Baseline run on old `run_with_env.sh` failed with `SC2124`, `SC1090`, and `SC2086`. |
| `run_with_env.sh` behaviour tests | `.github/workflows/ci.yml` | Old script failed on spaces in command arguments (`CMD=${@:2}` word-split) and did not return exit 2 on missing arguments or clear error messages on missing env files. |
| `systemd-analyze verify` and directive assertions | `.github/workflows/ci.yml` | Old `.service` files lacked `ProtectSystem=strict`, `NoNewPrivileges=true`, `Restart=on-failure`, and trailing newlines. Tags `1.2.8` to `1.2.16` also had `genieacs-fs.service` pointing at `genieacs-cwmp`. |
| Supervisor config parser check (standalone and drop-in) | `.github/workflows/ci.yml` | Old `supervisord.conf` had no `[group:genieacs]` section and no per-program `user=genieacs`, failing the group assertion. |
| `genieacs.env.example` and `genieacs.logrotate` checks | `.github/workflows/ci.yml` | Fails if `GENIEACS_UI_JWT_SECRET=` has a non-empty hardcoded value, if `GENIEACS_NBI_INTERFACE=127.0.0.1` is removed, or if `logrotate -d` reports a syntax error. |
| Zensical strict build and `site-check.py` | `.github/workflows/docs.yml` | Existing guard preserved. `tidy-report.md` and `user-journeys.md` are listed in `exclude_docs` in `zensical.toml` so no un-navigated page breaks the build. |

## Contract inventory

### Before

- Four systemd units (`genieacs-{cwmp,nbi,fs,ui}.service`) running `/opt/genieacs/bin/genieacs-<service>` as `User=genieacs` with `EnvironmentFile=/opt/genieacs/genieacs.env` and `KillMode=process`.
- `supervisord.conf` runnable standalone via `supervisord -c supervisord.conf` as `user=genieacs` in foreground (`nodaemon=true`), starting `/opt/genieacs/dist/bin/genieacs-<service>` with logs in `/var/log/genieacs/genieacs-<service>.log`.
- `run_with_env.sh <env-file> <command> [args...]` exporting variables from `<env-file>` and running `<command>`.

### After

- All existing binary paths, user names, environment file paths, log paths, and standalone `supervisord -c supervisord.conf` invocation remain compatible.
- Additions: `genieacs.target`, `genieacs.env.example`, `genieacs.logrotate`, `[group:genieacs]` in `supervisord.conf`, systemd hardening and restart policies, and strict error handling with `exec "$@"` in `run_with_env.sh`.

Contract compatibility: preserved for existing callers and `genieacs-container`.

## Decisions list

- Privileged ports (<1024): units set an empty `CapabilityBoundingSet=`. Operators who bind GenieACS directly to port 80 or 443 without a reverse proxy should add a systemd drop-in override with `AmbientCapabilities=CAP_NET_BIND_SERVICE` and `CapabilityBoundingSet=CAP_NET_BIND_SERVICE`.
- Standalone vs. drop-in Supervisord: `supervisord.conf` keeps `[supervisord]` so `genieacs-container` continues to run `supervisord -c supervisord.conf` directly, while system Supervisord installs strip `[supervisord]` with a single `awk` command documented in `docs/usage.md`.

## Blocked units

None.
