#!/usr/bin/env bash
# Run the sitemap-change-feed actor on two sitemap URLs.
# Usage: ./run_sitemap_change_feed.sh <current_sitemap_url> <previous_sitemap_url>
set -euo pipefail

CURRENT_URL="${1:?Usage: $0 <current_sitemap_url> <previous_sitemap_url>}"
PREVIOUS_URL="${2:?Usage: $0 <current_sitemap_url> <previous_sitemap_url>}"

: "${APIFY_TOKEN:?Set APIFY_TOKEN to your Apify API token}"

INPUT_JSON=$(cat <<JSON
{"baseUrl":"${CURRENT_URL}","compareUrl":"${PREVIOUS_URL}"}
JSON
)

echo "Running sitemap-change-feed actor..."
apify call 1EkYue4MgZLVQRfMB --input "$INPUT_JSON"
echo "Done. Check the Apify console for results."
