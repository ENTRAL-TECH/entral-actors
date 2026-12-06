#!/usr/bin/env bash
# Sitemap Change Feed v2 (PpOb56Wvwr1qcG9aT) — runnable example.
#
# Usage:
#   export APIFY_TOKEN=your-apify-token
#   ./run_sitemap_change_feed_v2.sh [SITEMAP_URL] [SNAPSHOT_KEY]
#
# Defaults: SITEMAP_URL=https://www.redhat.com/sitemap.xml, SNAPSHOT_KEY=example-<unix time>
# (a fresh key makes the first run report every URL as NEW; reuse the key to see only the diff).
# Prints the run's dataset rows as JSON. All the work is done by ../example.sh.
set -euo pipefail

SITEMAP_URL="${1:-https://www.redhat.com/sitemap.xml}"
SNAPSHOT_KEY="${2:-example-$(date +%s)}"
INPUT="$(python3 -c 'import json,sys; print(json.dumps({"targetUrl": sys.argv[1], "snapshotKey": sys.argv[2]}))' "$SITEMAP_URL" "$SNAPSHOT_KEY")"

exec "$(dirname "$0")/../example.sh" sitemap-v2 "$INPUT"
