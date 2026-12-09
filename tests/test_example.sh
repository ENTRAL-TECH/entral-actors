#!/usr/bin/env bash
# Offline test suite: stub curl, run every examples/run-*.sh in --dry-run mode,
# confirm each prints valid JSON with its required input field, and that the
# README carries the matching table row, store link and curl command.
set -uo pipefail
R="$(cd "$(dirname "$0")/.." && pwd)"
fail=0
ok()  { echo "ok   $1"; }
bad() { echo "FAIL $1"; fail=1; }

# ID | name | script | field
ACTORS="PpOb56Wvwr1qcG9aT|sitemap-change-feed-v2|run-sitemap-change-feed-v2.sh|targetUrl
1EkYue4MgZLVQRfMB|sitemap-change-feed|run-sitemap-change-feed.sh|targetUrl
ih4GenaEXJH3BKdYc|deployment-seo-robots-noindex-regression-check|run-noindex-regression-check.sh|criticalPages
U5WjidGzovhKI2Osk|inquiry-entry-regression-monitor|run-inquiry-entry-regression.sh|cta
2xy3nW4Zdw8Q1gV4P|inquiry-path-regression-checker|run-inquiry-path-regression-checker.sh|urls
br1hCJllBRJPWFM9c|ssl-cert-expiry-monitor|run-ssl-cert-expiry-monitor.sh|domains
a7PCC0NOvD1cKwwuY|http-security-header-audit|run-http-security-header-audit.sh|urls"

while IFS='|' read -r id name script field; do
  f="$R/examples/$script"
  [ -x "$f" ] || { bad "$script executable"; continue; }
  bash -n "$f" || { bad "$script syntax"; continue; }
  grep -qx "ACTOR_ID=\"$id\"" "$f" || bad "$script targets $id"
  out="$("$f" --dry-run 2>/dev/null)"
  python3 -c "import json,sys; assert '$field' in json.loads(sys.argv[1].splitlines()[-1])" "$out" \
    && ok "$id dry-run JSON has $field" || bad "$id dry-run JSON has $field"
  grep -qE "\`$id\`.*\\\$0\.001" "$R/README.md" && ok "$id README price row" || bad "$id README price row"
  grep -qF "https://apify.com/beaming_radiance_p9c/$name)" "$R/README.md" && ok "$id store link" || bad "$id store link"
  grep -qF "acts/$id/run-sync-get-dataset-items" "$R/README.md" && ok "$id curl command" || bad "$id curl command"
done <<< "$ACTORS"

[ "$fail" = 0 ] && echo "ALL TESTS PASS" || { echo "SOME TESTS FAILED"; exit 1; }
