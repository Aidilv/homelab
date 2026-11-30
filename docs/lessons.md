# Lessons learned

- **A network card that stalled during large transfers.** Disabling selected NIC offloads resolved a network
  stability issue during large transfers on this host.
- **`apt-listchanges` can block unattended upgrades on Debian 13.** It waited for input that never came. Removing it
  from headless containers fixed the stuck upgrades.
- **Docker in unprivileged LXC.** The Docker workloads tested here ran with nesting enabled and did not require
  `keyctl`.
- **Untrusted links need their own machine.** A dedicated browser container that is denied internal networks by
  default is simpler and safer than trying to sandbox a browser on a shared host.
- **Two agents need one lock.** With two agents able to change the same container, a tiny lock service with a
  journal makes sure only one of them works on a guest at a time, and leaves a record of who did what.
- **Alert on the second failure, not the first.** A single failed check can be a blip (a restart, a slow reply). Two
  in a row (10 minutes) is the threshold the sentinel uses.
