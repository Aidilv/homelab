# Architecture

```mermaid
flowchart TB
    internet((Internet))
    tailnet[[Tailscale tailnet]]
    subgraph host[Proxmox VE host]
        direction TB
        ops[AI operations VM]
        subgraph lxc[Unprivileged LXC containers]
            nas[NAS: Samba + Immich]
            dns[AdGuard Home DNS]
            dash[Homepage dashboard]
            codex[Sandboxed second agent]
            browser[Browser lab - LAN blocked]
            apps[Project staging apps]
            studio[Content studio]
        end
        disk[(Storage disk)]
    end
    phone[My phone]

    phone --- tailnet
    tailnet --- nas
    tailnet --- ops
    ops -->|SSH, key only| lxc
    ops -->|API token, least privilege| host
    nas --- disk
    host -->|scheduled backups| disk
    browser -->|outbound only| internet
```

## Principles

- **One job per guest.** Small containers that are easy to rebuild beat one large server.
- **No port forwards.** The home router has no configured inbound port forwards; remote access goes through
  Tailscale.
- **Untrusted content stays in a sandbox.** Links, videos and downloads from the internet are opened only in the
  browser lab, which is designed to deny access to internal networks by default, with an explicit exception for its
  configured DNS resolver.
- **Data and code are kept apart.** Containers keep their code and small databases; large shares live on separate
  storage that is mounted where it is needed.
