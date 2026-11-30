# Sentinel

A small health check for a Proxmox homelab. It needs `bash`, `curl`, `jq` and `dig`.

1. `cp sentinel.conf.example sentinel.conf && chmod 600 sentinel.conf`, then edit it.
2. Create a Proxmox API token with **privilege separation** and the read-only `PVEAuditor` role, limited to the paths
   you check. Save it as a single header line in `PVE_TOKEN_FILE` (mode 600), as shown in the example.
3. Copy the Proxmox CA (`/etc/pve/pve-root-ca.pem`) to `PVE_CA_FILE`, so that TLS is verified.
4. Run it as an unprivileged user. The script and its configuration (which is Bash) must be writable only by that
   user, in a directory that other users cannot modify.
5. Add it to cron: `*/5 * * * * /path/to/sentinel.sh`.

Alert lines in `alerts.log` look like `2026-01-01T00:00:00Z DOWN guest-901` and `... UP guest-901`. Connect them to
whatever notifies you.
