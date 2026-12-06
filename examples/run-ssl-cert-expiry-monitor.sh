#!/usr/bin/env bash
# one runnable .sh per actor: this file is the single runnable script for its actor, see README.md for all six.
# SSL Certificate Expiry Monitor (br1hCJllBRJPWFM9c) — runnable example, needs only bash and curl.
# Store: https://apify.com/beaming_radiance_p9c/ssl-cert-expiry-monitor
# Price: free to start: no PAY_PER_EVENT price is set on this Actor yet (planned $0.001 per domain row); Apify platform usage is billed to the account that owns APIFY_TOKEN.
#
# Usage:
#   export APIFY_TOKEN=your-apify-token        # https://console.apify.com/settings/integrations
#   ./examples/run-ssl-cert-expiry-monitor.sh ['INPUT_JSON'] > rows.json
#   ./examples/run-ssl-cert-expiry-monitor.sh --dry-run ['INPUT_JSON']     # print the request only; no token, no cost
#
# Input: domains (JSON array of host or host:port), optional port (default 443), timeoutMs (default 15000).
# Default input: {"domains":["example.com","expired.badssl.com"]}
# Calls run-sync-get-dataset-items: starts the run, waits up to 300 s and prints the rows as a JSON array.
# Exit code: 0 on HTTP 2xx, 1 on an API error (the error body goes to stderr), 2 on a usage error.
set -euo pipefail

ACTOR_ID="br1hCJllBRJPWFM9c"
API="${APIFY_API_BASE:-https://api.apify.com/v2}"
DRY_RUN=0
if [ "${1:-}" = "--dry-run" ]; then DRY_RUN=1; shift; fi
case "${1:-}" in -h|--help) sed -n '2,15p' "$0"; exit 0 ;; esac
DEFAULT_INPUT='{"domains":["example.com","expired.badssl.com"]}'
INPUT="${1:-$DEFAULT_INPUT}"
URL="$API/acts/$ACTOR_ID/run-sync-get-dataset-items?clean=true&format=json&timeout=300"

if [ "$DRY_RUN" = 1 ]; then
  printf 'POST %s\nAuthorization: Bearer $APIFY_TOKEN\nContent-Type: application/json\n\n%s\n' "$URL" "$INPUT"
  exit 0
fi
if [ -z "${APIFY_TOKEN:-}" ]; then
  echo "Set APIFY_TOKEN first: export APIFY_TOKEN=your-apify-token (https://console.apify.com/settings/integrations)" >&2
  exit 2
fi

BODY="$(mktemp)"; trap 'rm -f "$BODY"' EXIT
echo "Running $ACTOR_ID (waits up to 300 s) ..." >&2
STATUS="$(curl -sS -o "$BODY" -w '%{http_code}' -X POST "$URL" \
  -H "Authorization: Bearer $APIFY_TOKEN" \
  -H "Content-Type: application/json" \
  --data-binary "$INPUT")"
case "$STATUS" in
  2??) cat "$BODY"; echo ;;
  *) echo "Apify API returned HTTP $STATUS:" >&2; cat "$BODY" >&2; echo >&2; exit 1 ;;
esac
