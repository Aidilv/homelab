# Monitoring

## Sentinel (every 5 minutes)
[`scripts/sentinel/sentinel.sh`](../scripts/sentinel/sentinel.sh) runs from cron with a read-only Proxmox token. It
checks:

- that the Proxmox host answers, and that every guest that should run is running;
- that the storage pools report a size and are under 90% full;
- that the main web services answer on their health URLs, and that DNS returns an answer.

Sentinel logs health alerts after two consecutive failed checks (10 minutes), so short blips are ignored, and writes
a matching `UP` line when the service recovers. The operations agent reads the log and acts on it.

An optional daily lookup of Shodan InternetDB observations for the public IPv4 address flags ports that were not seen
before. It uses third-party data that can lag, so it does not verify current internet exposure. Exposure alerts are
handled separately from health alerts.

## Dashboard
Homepage shows the host and every container at a glance, with live CPU, memory and temperature metrics.
