<p align="center">
  <img src="docs/images/banner.svg" alt="GenieACS Services" width="900"/>
</p>

<h1 align="center">GenieACS Services</h1>

<p align="center">
  <a href="https://github.com/GeiserX/genieacs-services/tags"><img src="https://img.shields.io/github/v/tag/GeiserX/genieacs-services?style=flat-square" alt="Tag"/></a>
  <a href="https://github.com/GeiserX/genieacs-services/blob/main/LICENSE"><img src="https://img.shields.io/github/license/GeiserX/genieacs-services?style=flat-square" alt="License"/></a>
  <a href="https://github.com/GeiserX/genieacs-services/stargazers"><img src="https://img.shields.io/github/stars/GeiserX/genieacs-services?style=flat-square&logo=github" alt="GitHub Stars"/></a>
  <a href="https://owndata.club/projects/genieacs/"><img src="https://owndata.club/assets/badge/member.svg" alt="Member of OwnDataClub"/></a>
</p>

<p align="center"><strong>Systemd and Supervisord service files for GenieACS.</strong></p>

If you prefer Docker or Kubernetes, use [genieacs-container](https://github.com/GeiserX/genieacs-container). These files are for bare-metal Linux installs.

## Quick start

On a host where GenieACS is installed under `/opt/genieacs` and a `genieacs` user exists:

```bash
git clone https://github.com/GeiserX/genieacs-services && cd genieacs-services
sudo cp genieacs.env.example /opt/genieacs/genieacs.env
sudo sed -i "s|^GENIEACS_UI_JWT_SECRET=.*|GENIEACS_UI_JWT_SECRET=$(node -e "console.log(require('crypto').randomBytes(128).toString('hex'))")|" /opt/genieacs/genieacs.env
sudo chown genieacs:genieacs /opt/genieacs/genieacs.env && sudo chmod 600 /opt/genieacs/genieacs.env
sudo cp genieacs-*.service genieacs.target /etc/systemd/system/ && sudo systemctl daemon-reload
sudo systemctl enable --now genieacs.target
```

Tags `1.2.8` to `1.2.16` ship a `genieacs-fs.service` that starts `genieacs-cwmp` by mistake. Use tag `1.2.16-2` or `main`.

Follow the logs with `journalctl -f -u genieacs-cwmp`. Full setup instructions, including optional log rotation with [genieacs.logrotate](genieacs.logrotate), are in [Getting started](https://geiserx.github.io/genieacs-services/getting-started/). The Supervisord config needs its `[supervisord]` block removed before it goes under your distribution's Supervisord. [Usage](https://geiserx.github.io/genieacs-services/usage/#under-the-system-supervisord) has the exact command.

## Documentation

The full documentation is at [geiserx.github.io/genieacs-services](https://geiserx.github.io/genieacs-services/).

- [Getting started](https://geiserx.github.io/genieacs-services/getting-started/): install GenieACS where the units look for it, copy the units and env file, and check that the four services answer
- [Usage](https://geiserx.github.io/genieacs-services/usage/): day-to-day systemd and `genieacs.target` commands, log rotation, updating the files, the two ways to run Supervisord, and version tags
- [Configuration](https://geiserx.github.io/genieacs-services/configuration/): the paths, hardening, and user each file expects, a different install path, and the GenieACS environment file
- [How it works](https://geiserx.github.io/genieacs-services/how-it-works/): what each line of the units, `genieacs.target`, `supervisord.conf`, and `run_with_env.sh` does
- [Troubleshooting](https://geiserx.github.io/genieacs-services/troubleshooting/): symptoms seen on a real install, their cause, and the fix
- [Changelog](CHANGELOG.md): changes in each release

## Related projects

Part of the GenieACS family: [genieacs-container](https://github.com/GeiserX/genieacs-container), [genieacs-ansible](https://github.com/GeiserX/genieacs-ansible), [genieacs-mcp](https://github.com/GeiserX/genieacs-mcp), [genieacs-ha](https://github.com/GeiserX/genieacs-ha), [genieacs-sim-container](https://github.com/GeiserX/genieacs-sim-container). The full list is in [genieacs-container's related projects](https://github.com/GeiserX/genieacs-container/blob/main/docs/related.md).

## Useful tools & discounts

If you are choosing where to run GenieACS, these pair well with genieacs-services:

- **[Hostinger VPS](https://www.hostinger.com/vps-hosting?REFERRALCODE=ZETQINFOOMAB)** — a Linux VPS with root access, to run GenieACS under systemd or Supervisord; **up to 20% off** your first 12+ month plan (new customers, code `ZETQINFOOMAB`).
- **[Railway](https://railway.com?referralCode=QfZlHJ)** — run GenieACS as managed containers instead of system services; **$20 credit** when you upgrade to a paid plan.
- **[CashPilot](https://github.com/GeiserX/CashPilot)** — another project by the same author: a self-hosted dashboard that puts idle homelab hardware to work.
- More tools and discounts across GeiserX projects: **[geiserx.github.io/referrals](https://geiserx.github.io/referrals/)**.

<sub>Some links above may be affiliate links — if you use them, the author may earn a small commission at no extra cost to you, which helps keep this project maintained. Direct support: [GitHub Sponsors](https://github.com/sponsors/geiserx) · [Buy Me a Coffee](https://www.buymeacoffee.com/geiser).</sub>

## License

Open-source use is licensed under [GPL-3.0-or-later](LICENSE).

**Commercial Licensing:** Want to embed or bundle this project inside a closed-source or proprietary product without GPL-3.0 copyleft obligations? Commercial licenses are available — contact [acsdesk@protonmail.com](mailto:acsdesk@protonmail.com).
