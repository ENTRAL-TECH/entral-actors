#!/usr/bin/env bash
# one runnable .sh per actor: this file is the single runnable script for its actor, see README.md for all seven paid Actors.
# HTTP Security Header Audit (a7PCC0NOvD1cKwwuY) — runnable example, needs only bash and curl.
# Store: https://apify.com/beaming_radiance_p9c/http-security-header-audit
# Price: PAY_PER_EVENT, $0.001 per URL audited (apify-default-dataset-item), billed to the Apify account that owns APIFY_TOKEN.
#
# Usage:
#   export APIFY_TOKEN=your-apify-token        # https://console.apify.com/settings/integrations
#   ./examples/run-http-security-header-audit.sh ['INPUT_JSON'] > rows.json
#   ./examples/run-http-security-header-audit.sh --dry-run ['INPUT_JSON']     # print the request only; no token, no cost
#
# Input: urls (JSON array of pages, required; https:// assumed). Optional: minSeverity (info / warning / critical, default info), onlyProblems (default false), timeoutSecs (3-120, default 20).
# Default input: {"urls":["https://example.com","https://www.redhat.com"]}
# Calls run-sync-get-dataset-items: starts the run, waits up to 300 s and prints the rows as a JSON array.
# Exit code: 0 on HTTP 2xx, 1 on an API error (the error body goes to stderr), 2 on a usage error.
set -euo pipefail

ACTOR_ID="a7PCC0NOvD1cKwwuY"
API="${APIFY_API_BASE:-https://api.apify.com/v2}"
DRY_RUN=0
if [ "${1:-}" = "--dry-run" ]; then DRY_RUN=1; shift; fi
case "${1:-}" in -h|--help) sed -n '2,15p' "$0"; exit 0 ;; esac
DEFAULT_INPUT='{"urls":["https://example.com","https://www.redhat.com"]}'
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
