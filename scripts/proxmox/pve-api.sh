#!/usr/bin/env bash
# Read-only Proxmox API helper: GET requests only. Needs curl and jq.
# Usage: pve-api.sh /nodes   (or /nodes/<node>/status, /storage, ...)
# PVE_TOKEN_FILE holds one header line ("Authorization: PVEAPIToken=..."), passed with @file so the secret never
# appears in the process list. TLS is verified; set PVE_CA_FILE to the Proxmox CA for a self-signed host.
set -euo pipefail
BASE_URL=${PVE_URL:?set PVE_URL, e.g. https://pve.example.lan:8006/api2/json}
[[ "$BASE_URL" == https://* ]] || { echo "PVE_URL must use https://" >&2; exit 2; }
TOKEN_FILE=${PVE_TOKEN_FILE:-$HOME/.config/proxmox/token-header}
[[ -r "$TOKEN_FILE" ]] || { echo "Token file missing or unreadable" >&2; exit 1; }
path=${1:-}
[[ "$path" == /* ]] || { echo "Usage: pve-api.sh /<api-path>" >&2; exit 2; }
curl -fsS --connect-timeout 5 -X GET ${PVE_CA_FILE:+--cacert "$PVE_CA_FILE"} --header "@$TOKEN_FILE" "$BASE_URL$path" |
  jq '.data'
