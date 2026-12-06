#!/usr/bin/env bash
# one runnable .sh per actor: this file is the single runnable script for its actor, see README.md for all six.
# Inquiry Path Regression Checker (2xy3nW4Zdw8Q1gV4P) — runnable example, needs only bash and curl.
# Console: https://console.apify.com/actors/2xy3nW4Zdw8Q1gV4P  (works once the Actor is public; see README status note)
# Price: PAY_PER_EVENT, planned $0.002 per page checked (apify-default-dataset-item), billed to the Apify account that owns APIFY_TOKEN.
#
# Usage:
#   export APIFY_TOKEN=your-apify-token        # https://console.apify.com/settings/integrations
#   ./examples/run-inquiry-path-regression-checker.sh ['INPUT_JSON'] > rows.json
#   ./examples/run-inquiry-path-regression-checker.sh --dry-run ['INPUT_JSON']     # print the request only; no token, no cost
#
# Input: url (start page, usually the home page; the checker follows contact/quote/demo CTAs to find the form). Optional: urls, requireForm, requireCta, requireSubmitHandler.
# Default input: {"url":"https://apify.com"}
# Calls run-sync-get-dataset-items: starts the run, waits up to 300 s and prints the rows as a JSON array.
# Exit code: 0 on HTTP 2xx, 1 on an API error (the error body goes to stderr), 2 on a usage error.
set -euo pipefail

ACTOR_ID="2xy3nW4Zdw8Q1gV4P"
API="${APIFY_API_BASE:-https://api.apify.com/v2}"
DRY_RUN=0
if [ "${1:-}" = "--dry-run" ]; then DRY_RUN=1; shift; fi
case "${1:-}" in -h|--help) sed -n '2,15p' "$0"; exit 0 ;; esac
DEFAULT_INPUT='{"url":"https://apify.com"}'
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
