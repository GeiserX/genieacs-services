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

If you would rather run GenieACS in Docker or Kubernetes, use [genieacs-container](https://github.com/GeiserX/genieacs-container); these files are for bare-metal installs.

## Quick start

On a host where GenieACS is installed under `/opt/genieacs` and a `genieacs` user exists:

```bash
git clone https://github.com/GeiserX/genieacs-services && cd genieacs-services
sudo cp genieacs-*.service /etc/systemd/system/ && sudo systemctl daemon-reload
sudo systemctl enable --now genieacs-cwmp genieacs-nbi genieacs-fs genieacs-ui
```

Tags `1.2.8` to `1.2.16` ship a `genieacs-fs.service` that starts `genieacs-cwmp` by mistake. Take tag `1.2.16-1` or `main`.

Follow the logs with `journalctl -f -u genieacs-cwmp`. Installing GenieACS where the units look for it, and checking that the four services answer, is in [Getting started](https://geiserx.github.io/genieacs-services/getting-started/). The Supervisord config needs one change before it goes under your distribution's Supervisord. [Usage](https://geiserx.github.io/genieacs-services/usage/#under-the-system-supervisord) has it.

## Documentation

The full documentation is at [geiserx.github.io/genieacs-services](https://geiserx.github.io/genieacs-services/).

- [Getting started](https://geiserx.github.io/genieacs-services/getting-started/): install GenieACS where the units look for it, copy the units, check that the four services answer
- [Usage](https://geiserx.github.io/genieacs-services/usage/): day-to-day systemd commands, updating the files, the two ways to run the Supervisord config, which tag targets which GenieACS version
- [Configuration](https://geiserx.github.io/genieacs-services/configuration/): the paths and user each file expects, a different install path, the GenieACS environment file
- [How it works](https://geiserx.github.io/genieacs-services/how-it-works/): what each line of the units and the Supervisord config does, and how the units differ from GenieACS's guide
- [Troubleshooting](https://geiserx.github.io/genieacs-services/troubleshooting/): symptoms seen on a real install, their cause and the fix

## Related projects

Part of the GenieACS family: [genieacs-container](https://github.com/GeiserX/genieacs-container), [genieacs-ansible](https://github.com/GeiserX/genieacs-ansible), [genieacs-mcp](https://github.com/GeiserX/genieacs-mcp), [genieacs-ha](https://github.com/GeiserX/genieacs-ha), [genieacs-sim-container](https://github.com/GeiserX/genieacs-sim-container). The full list is in [genieacs-container's related projects](https://github.com/GeiserX/genieacs-container/blob/main/docs/related.md).

## Support this project

**Disclosure.** The hosting and hardware links below are affiliate or referral links: if you sign up or buy through them, the maintainer earns a commission at no extra cost to you.

- 20% off your first plan at [Hostinger VPS](https://www.hostinger.com/vps-hosting?REFERRALCODE=ZETQINFOOMAB) (code `ZETQINFOOMAB`): a Linux VPS with root access, to run GenieACS under systemd or Supervisord.
- Seeed's current referral promotions at [Seeed Studio](https://www.seeedstudio.com/?ref=z9chjIn) (code `z9chjIn`; they vary and are not always on): mini PCs and single-board computers to run a bare-metal ACS in a homelab or lab bench.

Every GeiserX discount and way to help is on [geiserx.github.io/referrals](https://geiserx.github.io/referrals/), and the [support page](https://geiserx.github.io/genieacs-services/support/) has the full list.

[CashPilot](https://github.com/GeiserX/CashPilot) is a self-hosted dashboard that runs passive-income apps on hardware you already have. What it earns depends on your country, ISP and hardware. Its sign-up links are referral links that also support these projects.

A star on GitHub helps other people find the project. You can also back the work on [GitHub Sponsors](https://github.com/sponsors/geiserx), [Patreon](https://www.patreon.com/geiser) or [Buy Me a Coffee](https://www.buymeacoffee.com/geiser).

## License

[GPL-3.0-or-later](LICENSE)
