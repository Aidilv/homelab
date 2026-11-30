#!/usr/bin/env bash
# Homelab sentinel: health checks every 5 minutes from cron. Alerts are appended to $STATE/alerts.log, which the
# operations agent reads. Settings come from sentinel.conf (copy sentinel.conf.example). Needs bash, curl, jq, dig.
# cron: */5 * * * * /path/to/sentinel.sh
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
CONF=${SENTINEL_CONF:-$HERE/sentinel.conf}
[ -r "$CONF" ] || { echo "sentinel: config $CONF not found (copy sentinel.conf.example)" >&2; exit 2; }
# The config is Bash: keep it (and this script) writable only by the user that runs the cron job.
# shellcheck source=sentinel.conf.example
. "$CONF"
[[ "$PVE_URL" == https://* ]] || { echo "sentinel: PVE_URL must use https://" >&2; exit 2; }
[ -r "$PVE_TOKEN_FILE" ] || { echo "sentinel: token file $PVE_TOKEN_FILE not readable" >&2; exit 2; }
STATE=${STATE:-$HOME/.local/state/sentinel}; mkdir -p "$STATE"
FAILS_TO_ALERT=${FAILS_TO_ALERT:-2}   # two 5-minute checks in a row = 10 minutes

log() { echo "$(date -u +%FT%TZ) $*" >> "$STATE/alerts.log"; }

check() { # name, command...
  local name=$1 f n; shift
  f="$STATE/$name.fails"; n=$(cat "$f" 2>/dev/null || echo 0)
  if "$@" >/dev/null 2>&1; then
    [ "$n" -ge "$FAILS_TO_ALERT" ] && log "UP $name"
    echo 0 > "$f"
  else
    n=$((n + 1)); echo "$n" > "$f"
    [ "$n" -eq "$FAILS_TO_ALERT" ] && log "DOWN $name"
  fi
}

# The token file holds one header line ("Authorization: PVEAPIToken=..."), passed with @file so the secret never
# appears in the process list. TLS is verified: point PVE_CA_FILE at the Proxmox CA for a self-signed host.
pve() { curl -fsS -m 8 ${PVE_CA_FILE:+--cacert "$PVE_CA_FILE"} --header "@$PVE_TOKEN_FILE" "$PVE_URL$1"; }
http_ok() { local c; c=$(curl -s -o /dev/null -m 10 -w '%{http_code}' "$1"); [[ "$c" =~ ^2 ]]; }   # use health URLs
guest_running() { pve "/cluster/resources?type=vm" | jq -e --argjson id "$1" '.data[] | select(.vmid == $id and .status == "running")'; }
storage_ok() { # at least one pool reports a size, and every pool is under 90% full
  pve "/nodes/$PVE_NODE/storage" | jq -e '[.data[] | select(.total > 0)] | length > 0 and all(.used / .total < 0.9)'
}
dns_ok() { [ -n "$(dig +short +time=3 +tries=2 "@$DNS_SERVER" "${DNS_TEST_NAME:-example.com}" A)" ]; }

check pve pve /version
for id in $EXPECTED_RUNNING; do check "guest-$id" guest_running "$id"; done
check storage storage_ok
for entry in "${HTTP_CHECKS[@]}"; do check "${entry%%=*}" http_ok "${entry#*=}"; done
[ -n "${DNS_SERVER:-}" ] && check dns dns_ok

# Optional, once a day: ports that Shodan InternetDB has observed on the public IPv4 address. This sends the address to
# two third parties (ipify, Shodan) and uses indexed data that can lag, so it is off unless EXPOSURE_CHECK=1.
observed_ports() { # prints a sorted comma list (empty when Shodan has no record); fails on any error
  local ip reply code
  ip=$(curl -fsS -m 10 https://api.ipify.org) || return 1
  reply=$(curl -sS -m 15 -w '\n%{http_code}' "https://internetdb.shodan.io/$ip") || return 1
  code=${reply##*$'\n'}
  case $code in
    200) jq -er '.ports | if type == "array" then sort | join(",") else error("unexpected response") end' <<<"${reply%$'\n'*}" ;;
    404) echo "" ;;   # Shodan has no record of this address
    *) return 1 ;;
  esac
}

if [ "${EXPOSURE_CHECK:-0}" = 1 ] && [ "$(cat "$STATE/exposure.day" 2>/dev/null)" != "$(date -u +%F)" ] &&
  ports=$(observed_ports); then
  base="$STATE/exposure.ports"
  if [ -f "$base" ]; then
    new=$(comm -13 <(tr ',' '\n' < "$base" | sort) <(tr ',' '\n' <<<"$ports" | sort) | grep -v '^$' | paste -sd,)
    [ -n "$new" ] && log "EXPOSURE ports newly observed by Shodan InternetDB: $new"
  fi
  echo "$ports" > "$base"
  date -u +%F > "$STATE/exposure.day"   # only after a valid answer, so a failed lookup is retried
fi
