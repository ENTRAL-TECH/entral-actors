#!/usr/bin/env bash
set -euo pipefail
R=/home/entral/projects/entral-actors
test -f "$R/README.md"
test -f "$R/examples/run_sitemap_change_feed.sh"
test -f "$R/.gitignore"
grep -q '1EkYue4MgZLVQRfMB' "$R/README.md"
grep -q 'PpOb56Wvwr1qcG9aT' "$R/README.md"
grep -q 'ih4GenaEXJH3BKdYc' "$R/README.md"
grep -q 'U5WjidGzovhKI2Osk' "$R/README.md"
grep -q 'store.apify.com/actors/' "$R/README.md"
grep -q 'curl -s -X POST' "$R/README.md"
grep -q '0.001' "$R/README.md"
test -x "$R/examples/run_sitemap_change_feed.sh"
test -s "$R/.gitignore"
echo "ALL CHECKS PASS"
