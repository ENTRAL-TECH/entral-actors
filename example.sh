#!/usr/bin/env bash
# Run one of the four ENTRAL Apify Actors end-to-end and print its JSON output.
#
# Usage:
#   export APIFY_TOKEN=your-apify-token     # https://console.apify.com/settings/integrations
#   ./example.sh [ACTOR] [INPUT_JSON]
#   ./example.sh --dry-run [ACTOR] [INPUT_JSON]   # print the request, call nothing
#
# ACTOR is a short name or an actor ID (default: sitemap-v2):
#   sitemap-v2  PpOb56Wvwr1qcG9aT  Sitemap Change Feed v2          input: targetUrl, snapshotKey
#   sitemap     1EkYue4MgZLVQRfMB  Sitemap Change Feed (v0.7)      input: targetUrl, snapshotKey
#   noindex     ih4GenaEXJH3BKdYc  Deployment SEO Robots Noindex   input: criticalPages
#   inquiry     U5WjidGzovhKI2Osk  Inquiry Entry Regression Monitor input: urls, cta
#
# INPUT_JSON overrides the default input for that actor, e.g.
#   ./example.sh noindex '{"criticalPages":["https://example.com/","https://example.com/pricing"]}'
#
# Steps: 1) POST /v2/acts/ID/runs  2) poll the run until it finishes
#        3) GET the run's dataset items and print them as JSON on stdout.
# Progress goes to stderr, so `./example.sh > rows.json` keeps only the JSON.
# Requirements: bash, curl, python3. Exit code: 0 when the run SUCCEEDED, 1 otherwise.

set -euo pipefail

API="${APIFY_API_BASE:-https://api.apify.com/v2}"
POLL_SECONDS="${POLL_SECONDS:-5}"
MAX_WAIT_SECONDS="${MAX_WAIT_SECONDS:-600}"

DRY_RUN=0
if [ "${1:-}" = "--dry-run" ]; then DRY_RUN=1; shift; fi

ACTOR="${1:-sitemap-v2}"
INPUT="${2:-}"
STAMP="$(date +%s)"

case "$ACTOR" in
  sitemap-v2|PpOb56Wvwr1qcG9aT)
    ACTOR_ID="PpOb56Wvwr1qcG9aT"
    DEFAULT_INPUT="{\"targetUrl\": \"https://www.redhat.com/sitemap.xml\", \"snapshotKey\": \"example-${STAMP}\"}" ;;
  sitemap|1EkYue4MgZLVQRfMB)
    ACTOR_ID="1EkYue4MgZLVQRfMB"
    DEFAULT_INPUT="{\"targetUrl\": \"https://www.redhat.com/sitemap.xml\", \"snapshotKey\": \"example-${STAMP}\"}" ;;
  noindex|ih4GenaEXJH3BKdYc)
    ACTOR_ID="ih4GenaEXJH3BKdYc"
    DEFAULT_INPUT='{"criticalPages": ["https://www.redhat.com/en", "https://www.redhat.com/en/about"]}' ;;
  inquiry|U5WjidGzovhKI2Osk)
    ACTOR_ID="U5WjidGzovhKI2Osk"
    DEFAULT_INPUT='{"urls": ["https://httpbin.org/forms/post"], "cta": "Submit order"}' ;;
  -h|--help)
    sed -n '2,21p' "$0"; exit 0 ;;
  *)
    echo "Unknown actor: $ACTOR (use sitemap-v2, sitemap, noindex, inquiry or an actor ID above)" >&2
    exit 2 ;;
esac
INPUT="${INPUT:-$DEFAULT_INPUT}"

# Validate the input JSON before spending anything.
if ! printf '%s' "$INPUT" | python3 -c 'import sys,json; json.load(sys.stdin)' 2>/dev/null; then
  echo "Error: INPUT_JSON is not valid JSON: $INPUT" >&2
  exit 2
fi

log() { echo "$@" >&2; }
json_get() {  # json_get <python expression over d>  (reads JSON on stdin)
  python3 -c "import sys,json; d=json.load(sys.stdin); v=$1; print('' if v is None else v)"
}

log "Actor:  $ACTOR_ID"
log "Input:  $INPUT"

if [ "$DRY_RUN" = 1 ]; then
  echo "curl -s -X POST '${API}/acts/${ACTOR_ID}/runs' -H 'Authorization: Bearer \$APIFY_TOKEN' -H 'Content-Type: application/json' -d '${INPUT}'"
  exit 0
fi

if [ -z "${APIFY_TOKEN:-}" ]; then
  log "Error: set APIFY_TOKEN first:  export APIFY_TOKEN=your-token"
  log "Free token: https://console.apify.com/settings/integrations"
  exit 1
fi

AUTH=(-H "Authorization: Bearer ${APIFY_TOKEN}")

# 1. Start the run
RESPONSE="$(curl -s -X POST "${API}/acts/${ACTOR_ID}/runs" "${AUTH[@]}" \
  -H "Content-Type: application/json" -d "$INPUT")"
RUN_ID="$(printf '%s' "$RESPONSE" | json_get "d.get('data',{}).get('id')" 2>/dev/null || true)"
if [ -z "$RUN_ID" ]; then
  log "Error: the run did not start. Apify answered:"
  log "$RESPONSE"
  exit 1
fi
DATASET_ID="$(printf '%s' "$RESPONSE" | json_get "d['data'].get('defaultDatasetId')")"
log "Run:    $RUN_ID  (https://console.apify.com/actors/${ACTOR_ID}/runs/${RUN_ID})"

# 2. Wait for the run to finish
WAITED=0
while :; do
  RUN="$(curl -s "${API}/actor-runs/${RUN_ID}" "${AUTH[@]}")"
  STATUS="$(printf '%s' "$RUN" | json_get "d.get('data',{}).get('status')" 2>/dev/null || true)"
  case "$STATUS" in
    SUCCEEDED|FAILED|ABORTED|TIMED-OUT) break ;;
  esac
  if [ "$WAITED" -ge "$MAX_WAIT_SECONDS" ]; then
    log "Error: run still '$STATUS' after ${MAX_WAIT_SECONDS}s; check the console link above."
    exit 1
  fi
  sleep "$POLL_SECONDS"; WAITED=$((WAITED + POLL_SECONDS))
done
[ -n "$DATASET_ID" ] || DATASET_ID="$(printf '%s' "$RUN" | json_get "d['data'].get('defaultDatasetId')")"
log "Status: $STATUS"

# 3. Print the dataset rows as JSON (the endpoint returns a JSON array)
ITEMS="$(curl -s "${API}/datasets/${DATASET_ID}/items?clean=true&format=json&limit=1000" "${AUTH[@]}")"
printf '%s' "$ITEMS" | python3 -c '
import sys, json
rows = json.load(sys.stdin)
print(json.dumps(rows, indent=2, ensure_ascii=False))
print(f"{len(rows)} rows", file=sys.stderr)
'

[ "$STATUS" = "SUCCEEDED" ]
