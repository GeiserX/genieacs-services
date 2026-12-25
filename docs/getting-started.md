---
title: "Install GenieACS systemd units, env file, and logrotate"
description: "Install GenieACS under /opt/genieacs, generate GENIEACS_UI_JWT_SECRET, enable genieacs.target with systemd, configure logrotate, and verify ports."
---

# Getting started

These files run GenieACS on a Linux host. They do not install GenieACS itself. This page installs GenieACS 1.2.16 where the systemd units expect it, starts the four services with `genieacs.target`, and checks that they answer.

## Before you start

- A Linux host with systemd.
- Node.js 12.13 or later and MongoDB 3.6 or later, running. GenieACS's [installation guide](https://docs.genieacs.com/en/latest/installation-guide.html) links the install steps for both.
- `git`, to clone this repository.

## Install GenieACS where the units expect it

The units run `/opt/genieacs/bin/genieacs-<service>` as the user `genieacs`. Installing from npm with `--prefix /opt/genieacs` places the four binaries there:

```bash
sudo npm install -g --prefix /opt/genieacs genieacs@1.2.16
sudo useradd --system --no-create-home --user-group genieacs
sudo mkdir -p /opt/genieacs/ext /var/log/genieacs
sudo chown genieacs:genieacs /opt/genieacs/ext /var/log/genieacs
```

Clone this repository, copy the environment template, and generate a random JWT secret for the web UI:

```bash
git clone https://github.com/GeiserX/genieacs-services && cd genieacs-services
sudo cp genieacs.env.example /opt/genieacs/genieacs.env
sudo sed -i "s|^GENIEACS_UI_JWT_SECRET=.*|GENIEACS_UI_JWT_SECRET=$(node -e "console.log(require('crypto').randomBytes(128).toString('hex'))")|" /opt/genieacs/genieacs.env
sudo chown genieacs:genieacs /opt/genieacs/genieacs.env
sudo chmod 600 /opt/genieacs/genieacs.env
```

`genieacs.env.example` binds `genieacs-nbi` to `127.0.0.1` by default because NBI has no built-in authentication.

If GenieACS is already installed somewhere else, such as `/usr/bin` after a plain `sudo npm install -g genieacs`, see [A different install path](configuration.md#a-different-install-path). [The environment file](configuration.md#the-environment-file) lists the settings the file can hold.

## Install the systemd units

Copy the four service units and the umbrella target, then enable and start `genieacs.target`:

```bash
sudo cp genieacs-*.service genieacs.target /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now genieacs.target
```

To rotate the access and debug logs under `/var/log/genieacs/`, also install the logrotate config:

```bash
sudo cp genieacs.logrotate /etc/logrotate.d/genieacs
```

Take the files from tag `1.2.16-2` or `main`. Tags `1.2.8` to `1.2.16` ship a `genieacs-fs.service` that starts `genieacs-cwmp` by mistake. See [Troubleshooting](troubleshooting.md#the-file-server-never-listens-on-port-7567).

## Check that it works

```console
$ systemctl is-active genieacs-cwmp genieacs-nbi genieacs-fs genieacs-ui
active
active
active
active
$ journalctl -u genieacs-cwmp -n 3 -o cat
2026-09-30T18:40:31.093Z [INFO] genieacs-cwmp starting; pid=10048 version="1.2.16+26032938e9"
2026-09-30T18:40:33.025Z [INFO] Worker listening; pid=10089 address="::" port=7547
2026-09-30T18:40:33.035Z [INFO] Worker listening; pid=10090 address="::" port=7547
$ curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:7557/devices
200
$ curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:3000/
200
```

The install works when all four units are `active`, the journal shows `Worker listening` (one line per CPU core), and ports 7557 and 3000 answer 200. Open `http://<this host>:3000/` in a browser, and point a device's ACS URL at `http://<this host>:7547/`. GenieACS's [documentation](https://docs.genieacs.com/) covers presets, provisions, and virtual parameters.

## With Supervisord instead

Remove the `[supervisord]` block before copying `supervisord.conf` under your distribution's Supervisord. Both ways to run it are in [Usage](usage.md#supervisord).
