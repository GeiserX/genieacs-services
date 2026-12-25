---
title: "Paths, install directories, hardening, and genieacs.env"
description: "Compare systemd and Supervisord paths, adapt ExecStart for custom npm installs, configure GENIEACS_* variables, and keep NBI bound to 127.0.0.1."
---

# Configuration

The service files define where GenieACS lives, which user runs it, how systemd sandboxes it, and where its settings come from. GenieACS's own settings live in `/opt/genieacs/genieacs.env`.

## What the files expect

| | systemd units | `supervisord.conf` |
|---|---|---|
| Binaries | `/opt/genieacs/bin/genieacs-<service>` | `/opt/genieacs/dist/bin/genieacs-<service>` |
| User and group | `genieacs:genieacs` (`User=`, `Group=`) | `genieacs` (`user=` in `[supervisord]` and each `[program:]`) |
| Settings | `/opt/genieacs/genieacs.env` (`EnvironmentFile=`) | process environment, or `/opt/genieacs/genieacs.env` through `run_with_env.sh` |
| Working directory | `/opt/genieacs` | `/opt/genieacs` |
| Process log | systemd journal (`LogsDirectory=genieacs` creates `/var/log/genieacs`) | `/var/log/genieacs/genieacs-<service>.log` (50 MB x 5) |
| After a crash | restarted after 5s (`Restart=on-failure`) | restarted (`autorestart=true`, `startsecs=5`, `startretries=3`) |
| Group control | `genieacs.target` (`PartOf=genieacs.target`) | `[group:genieacs]` (`supervisorctl restart genieacs:*`) |

`/opt/genieacs/bin/` is where `npm install -g --prefix /opt/genieacs` puts the binaries. `/opt/genieacs/dist/bin/` is where a source build (`npm run build` in `/opt/genieacs`) puts them, which is how [genieacs-container](https://github.com/GeiserX/genieacs-container) builds GenieACS.

## A different install path

For the systemd units, change `ExecStart` before copying them. After a plain `sudo npm install -g genieacs`, the binaries are in `/usr/bin/`:

```bash
sed -i 's|/opt/genieacs/bin/|/usr/bin/|' genieacs-*.service
```

For `supervisord.conf` on an npm install under `/opt/genieacs`, link the directory it expects to the one npm created:

```bash
sudo mkdir -p /opt/genieacs/dist && sudo ln -s /opt/genieacs/bin /opt/genieacs/dist/bin
```

If you need GenieACS to write to a path outside `/var/log/genieacs`, add a systemd drop-in override (`sudo systemctl edit genieacs-<service>`) with `ReadWritePaths=/your/path`. Because `CapabilityBoundingSet=` is empty, binding ports below 1024 requires a reverse proxy or a drop-in override adding `CAP_NET_BIND_SERVICE`.

## The environment file

Start from `genieacs.env.example` in the repository root. Every GenieACS setting is an environment variable with the `GENIEACS_` prefix. The full list is on GenieACS's [Environment variables](https://docs.genieacs.com/en/latest/environment-variables.html) page.

| Variable | Default in `genieacs.env.example` | Change it when |
|---|---|---|
| `GENIEACS_MONGODB_CONNECTION_URL` | `mongodb://127.0.0.1/genieacs` | MongoDB runs on another host or needs authentication |
| `GENIEACS_UI_JWT_SECRET` | empty (required) | always: generate a random hex secret before starting `genieacs-ui` |
| `GENIEACS_NBI_INTERFACE` | `127.0.0.1` | you need remote NBI access behind a firewall or reverse proxy |
| `GENIEACS_CWMP_PORT`, `GENIEACS_NBI_PORT`, `GENIEACS_FS_PORT`, `GENIEACS_UI_PORT` | `7547`, `7557`, `7567`, `3000` | a port is already in use |
| `GENIEACS_CWMP_ACCESS_LOG_FILE` and `NBI`, `FS`, `UI` equivalents | `/var/log/genieacs/genieacs-*-access.log` | you want access logs in a different path or in the journal |
| `GENIEACS_EXT_DIR` | `/opt/genieacs/ext` | you keep extension scripts in another directory |

Write one `NAME=value` per line and put any value with spaces in double quotes. systemd accepts either form, but `run_with_env.sh` sources the file with bash, where `NAME=two words` fails with `words: command not found`.

Keep `/opt/genieacs/genieacs.env` owned by `genieacs:genieacs` with mode `600`. It holds the UI JWT secret and may hold a MongoDB password. systemd reads it as root before dropping privileges, while under Supervisord `run_with_env.sh` runs as `genieacs` and must be able to read it.

After changing the file, restart all four services:

```bash
sudo systemctl restart genieacs.target
```
