---
title: "Fix port 7567, MongoDB, 203/EXEC, and Supervisord errors"
description: "Resolve genieacs-fs binding errors, MongoServerSelectionError, status 203/EXEC, Supervisor PermissionError, missing supervisorctl section, and env quoting."
---

# Troubleshooting

Each entry below was verified on Ubuntu 24.04 with systemd, Supervisor 4.2.5, and GenieACS 1.2.16.

## The file server never listens on port 7567

`genieacs-fs` shows `active`, nothing answers on 7567, and `journalctl -u genieacs-fs` repeats:

```text
[ERROR] Uncaught exception; ... exceptionMessage="bind EADDRINUSE :::7547"
[ERROR] Worker died; ... exitCode=0
```

**Cause:** the unit came from a tag between `1.2.8` and `1.2.16`. In those tags, `genieacs-fs.service` runs `genieacs-cwmp`, which cannot bind port 7547 while the real `genieacs-cwmp` holds it. Tag `1.2.16-1` and later fix this.

**Fix:** check out tag `1.2.16-2` (or `main`), copy the units, and restart:

```bash
grep ExecStart /etc/systemd/system/genieacs-fs.service   # wrong: .../genieacs-cwmp
git fetch --tags && git checkout 1.2.16-2
sudo cp genieacs-*.service genieacs.target /etc/systemd/system/ && sudo systemctl daemon-reload
sudo systemctl restart genieacs.target
```

## A service shows failed after a crash

`systemctl status genieacs-nbi` says `failed` and its port does not answer.

**Cause:** on tag `1.2.16-1` and earlier, the units had no `Restart=` line, so systemd left a crashed service down. On `1.2.16-2` and later, `Restart=on-failure` retries every 5 seconds until systemd's start-limit burst is reached.

**Fix:** read why it stopped with `journalctl -u genieacs-nbi -n 50`, fix the root cause (such as a missing env variable or port conflict), then run `sudo systemctl reset-failed genieacs-nbi && sudo systemctl start genieacs-nbi`.

## Workers die with MongoServerSelectionError

The unit says `active`, but about 30 seconds after it starts the journal shows:

```text
[ERROR] Uncaught exception; ... exceptionName="MongoServerSelectionError" exceptionMessage="connect ECONNREFUSED 127.0.0.1:27017"
[ERROR] Worker died; ... exitCode=1
```

**Cause:** MongoDB is not running, or `GENIEACS_MONGODB_CONNECTION_URL` points to the wrong host. The units order after `mongod.service` when present, but they do not require a local MongoDB instance.

**Fix:** start MongoDB (`sudo systemctl start mongod`), check the URL in [the environment file](configuration.md#the-environment-file), then run `sudo systemctl restart genieacs.target`.

## A service fails with status 203/EXEC

`systemctl status` shows `code=exited, status=203/EXEC`.

**Cause:** systemd could not run the binary in `ExecStart`, which defaults to `/opt/genieacs/bin/genieacs-<service>`. GenieACS is installed somewhere else, or not installed yet.

**Fix:** see [A different install path](configuration.md#a-different-install-path).

## Supervisor fails to start with PermissionError

After copying `supervisord.conf` unchanged into `/etc/supervisor/conf.d/`, `supervisor.service` keeps restarting and its journal shows:

```text
PermissionError: [Errno 13] Permission denied: '/var/log/supervisor/supervisord.log'
supervisor.service: Failed with result 'exit-code'.
```

**Cause:** the file's `[supervisord]` section merges into the system config, so Supervisord switches to `genieacs` before opening its own log.

**Fix:** replace the copy using the `awk` command in [Under the system Supervisord](usage.md#under-the-system-supervisord) so the `[supervisord]` section is stripped.

## supervisorctl says the ini file has no supervisorctl section

`supervisorctl status` answers `Error: .ini file does not include supervisorctl section`.

**Cause:** you ran it from the clone of this repository. `supervisorctl` reads `./supervisord.conf` before `/etc/supervisor/supervisord.conf`.

**Fix:** run it from another directory, or pass the system config path: `sudo supervisorctl -c /etc/supervisor/supervisord.conf status`.

## A setting is empty under Supervisord

A service started through `run_with_env.sh` ignores a setting, and its log in `/var/log/genieacs/` shows `<word>: command not found`.

**Cause:** a value with spaces has no quotes in `genieacs.env`. The script sources the file with bash.

**Fix:** put the value in double quotes, then run `sudo supervisorctl -c /etc/supervisor/supervisord.conf restart genieacs:*`.

## Reporting a bug

Open an [issue](https://github.com/GeiserX/genieacs-services/issues) with:

- the Linux distribution and version, and whether you use systemd or Supervisord
- the GenieACS version (`journalctl -u genieacs-cwmp | grep starting` shows it) and how it was installed
- the tag or commit of these files you copied
- the output of `systemctl status <service>` and `journalctl -u <service> -n 50`

Never paste `genieacs.env`: it holds the UI's JWT secret and may hold a MongoDB password.
