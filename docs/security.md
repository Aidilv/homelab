# Security

These are the baseline controls for managed guests.

## Access
- SSH with keys only. Password login is off, and each client gets its own key.
- Root login is limited to keys.
- The AI agent's API token for Proxmox is read-only. A separate, narrower helper makes changes, and only for
  approved actions.

## Network
- The Proxmox firewall is on for every guest, with a default-deny inbound policy. Only the ports a guest needs are
  allowed, and only from the networks that need them.
- The browser lab is designed to deny access to internal networks by default, with an explicit exception for its
  configured DNS resolver.
- DNS goes through AdGuard Home, which filters ads and trackers for the whole house.
- The home router has no configured inbound port forwards.

## Software
- Unprivileged LXC containers by default. Docker runs inside them with nesting where a service needs it.
- `unattended-upgrades` on every Debian guest, plus a scheduled security patrol by the AI agent (see
  [AI operations](ai-operations.md)).
- Software comes from official sources only (Debian, vendor apt repositories, signed releases with verified
  checksums).

## Secrets
- Secrets live in files with mode 600, never in git, scripts or command lines.
- Scan repositories for secrets before pushing.
