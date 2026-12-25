---
title: "Manage services with systemd, Supervisord, and logrotate"
description: "Start, stop, update, and rotate logs for all four GenieACS services via genieacs.target, run standalone or system Supervisord, and use run_with_env.sh."
---

# Usage

This page covers day-to-day commands for the four services, log rotation, updating the files, the two ways to run Supervisord, and which tag targets which GenieACS version. Installing is in [Getting started](getting-started.md). The paths each file expects are in [Configuration](configuration.md).

## Systemd

| Service | What it is | Port |
|---|---|---|
| `genieacs-cwmp` | the TR-069 endpoint devices inform to | 7547 |
| `genieacs-nbi` | the northbound REST API | 7557 |
| `genieacs-fs` | the file server for firmware and config files | 7567 |
| `genieacs-ui` | the web UI | 3000 |

The ports are GenieACS's defaults. [The environment file](configuration.md#the-environment-file) can change them.

Manage all four services together with `genieacs.target`, or manage any single service on its own:

```bash
sudo systemctl restart genieacs.target       # restart all four after changing genieacs.env
sudo systemctl stop genieacs.target          # stop all four
systemctl status genieacs-cwmp               # check one service
journalctl -f -u genieacs-cwmp               # follow one service's process log
sudo systemctl disable --now genieacs-ui     # stop one service and keep it off at boot
```

Process logs go to the journal. Access logs go where `GENIEACS_*_ACCESS_LOG_FILE` points, which is `/var/log/genieacs/` with `genieacs.env.example`. Each service restarts automatically on failure after 5 seconds.

## Log rotation

Copy `genieacs.logrotate` into `/etc/logrotate.d/genieacs` to rotate `/var/log/genieacs/*.log` and `/var/log/genieacs/genieacs-debug.yaml` daily (14 compressed backups, using `copytruncate` so GenieACS does not need a restart):

```bash
sudo cp genieacs.logrotate /etc/logrotate.d/genieacs
sudo logrotate -d /etc/logrotate.d/genieacs
```

## Updating the files

```bash
cd genieacs-services && git pull
sudo cp genieacs-*.service genieacs.target /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl restart genieacs.target
```

## Supervisord

`supervisord.conf` runs the same four services under Supervisord inside a `[group:genieacs]` group and restarts any service that exits. It starts them from `/opt/genieacs/dist/bin/` (for an npm install, see [A different install path](configuration.md#a-different-install-path)) and writes combined stdout and stderr logs to `/var/log/genieacs/genieacs-<service>.log`. That directory must exist and belong to `genieacs`.

### As its own Supervisord

This is how the [genieacs-container](https://github.com/GeiserX/genieacs-container) image runs it. The file is Supervisord's only config. Supervisord switches to `genieacs` and stays in the foreground, so run it under a container or a parent supervisor:

```bash
sudo supervisord -c /path/to/genieacs-services/supervisord.conf
```

### Under the system Supervisord

Do not copy `supervisord.conf` unchanged into `/etc/supervisor/conf.d/`. Its `[supervisord]` section merges into the system config, which breaks `supervisor.service` with a `PermissionError` on restart. See [Troubleshooting](troubleshooting.md#supervisor-fails-to-start-with-permissionerror).

Strip the `[supervisord]` section and enable the `run_with_env.sh` command lines so the services load `/opt/genieacs/genieacs.env` just like the systemd units do:

```bash
sudo install -m 755 run_with_env.sh /usr/local/bin/run_with_env.sh
awk '/^\[supervisord\]/{skip=1; next} /^\[/{skip=0} !skip' supervisord.conf \
  | sed -e 's/^;command=/command=/' -e '/^command=\/opt/d' \
  | sudo tee /etc/supervisor/conf.d/genieacs.conf >/dev/null
cd / && sudo supervisorctl reread && sudo supervisorctl update && sudo supervisorctl status
```

`supervisorctl status` should list `genieacs:genieacs-cwmp`, `genieacs:genieacs-nbi`, `genieacs:genieacs-fs`, and `genieacs:genieacs-ui` as `RUNNING`. You can restart all four with:

```bash
sudo supervisorctl restart genieacs:*
```

## run_with_env.sh

```bash
run_with_env.sh <env-file> <command> [args...]
```

The script checks that `<env-file>` exists and is readable, exports every variable in it, and replaces itself with `<command>` using `exec`. Because it uses `exec`, stop signals such as `SIGTERM` from Supervisord go straight to GenieACS. It exits with code `2` on missing arguments and code `1` if the env file is missing or unreadable. The env file must be valid bash. See [the environment file](configuration.md#the-environment-file).

## Versions

Git tags name the GenieACS version the files target. A `-N` suffix marks a later revision of the files for the same GenieACS version:

| Tag | Notes |
|---|---|
| `1.2.0` | GenieACS 1.2.0-beta, units run from `/opt/genieacs/dist/bin/` |
| `1.2.8` | `genieacs-fs.service` starts `genieacs-cwmp` by mistake |
| `1.2.13` to `1.2.16` | same `genieacs-fs.service` mistake |
| `1.2.16-1` | GenieACS 1.2.16 with the fixed `genieacs-fs.service` |
| `1.2.16-2` | hardened systemd units, `genieacs.target`, `genieacs.env.example`, `genieacs.logrotate`, hardened `run_with_env.sh` and `supervisord.conf` |

[genieacs-container](https://github.com/GeiserX/genieacs-container) uses `supervisord.conf` and `run_with_env.sh` from this repository. The `1.1` branch holds the files for GenieACS 1.1.
