<div align="center">

# Homelab

A single mini PC running Proxmox VE, managed day to day by an AI operations agent under clear human-approval rules.

![Proxmox VE](https://img.shields.io/badge/Proxmox_VE-E57000?style=flat&logo=proxmox&logoColor=white)
![Debian](https://img.shields.io/badge/Debian-A81D33?style=flat&logo=debian&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=flat&logo=docker&logoColor=white)
![Tailscale](https://img.shields.io/badge/Tailscale-242424?style=flat&logo=tailscale&logoColor=white)
![Bash](https://img.shields.io/badge/Bash-4EAA25?style=flat&logo=gnubash&logoColor=white)

</div>

## What it is

One small-form-factor PC with 32 GB of RAM and a separate storage disk runs Proxmox VE.
On it sit about a dozen guests: mostly unprivileged Debian LXC containers, plus one VM. Each guest has one job, so it
can be rebuilt, backed up or switched off on its own.

The interesting part is how it is run. An AI coding agent (Claude Code) in its own VM does the routine operations:
- patching;
- health checks;
- building new services;
- answering alerts.

It works inside written rules: anything irreversible, anything that costs money, anything exposed to the internet,
and any change to credentials needs my explicit approval first.

## Services

| Area | What runs there |
|------|-----------------|
| Storage and photos | Samba file shares and Immich (self-hosted photo library) |
| Network | AdGuard Home for DNS filtering; Tailscale for remote access (no ports forwarded to the home network) |
| Dashboard | Homepage with live host and container metrics |
| Operations | The AI operations VM; a second, sandboxed agent (OpenAI Codex) that shares a one-at-a-time lock with it |
| Isolation | A browser lab: a headless browser for untrusted links, denied access to internal networks by default |
| Projects | Staging environments for my own web apps and study projects, and a content-studio dashboard |

## Documents

- [Architecture](docs/architecture.md): how the pieces fit together.
- [Security](docs/security.md): the rules every guest follows.
- [Monitoring](docs/monitoring.md): what is watched and how alerts reach me.
- [Backups](docs/backups.md): what is backed up, where, and how often.
- [AI operations](docs/ai-operations.md): how an AI agent runs the lab safely.
- [Lessons learned](docs/lessons.md): problems I hit and how they were fixed.

## Scripts

- [`scripts/sentinel`](scripts/sentinel): a health check that runs from cron every 5 minutes, using a read-only Proxmox token.
- [`scripts/proxmox`](scripts/proxmox): a read-only Proxmox API helper (GET requests only).
- [`scripts/wol`](scripts/wol): a Wake-on-LAN sender with no dependencies.

All addresses, names and keys in this repository are examples. Copy the `.example` files and fill in your own values.

## License

[MIT](LICENSE)
