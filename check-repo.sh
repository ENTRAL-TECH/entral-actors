#!/usr/bin/env bash
# Offline repo check: every paid Actor has its ID, price, Store link and curl command in README.md
# and one runnable examples/ script whose dry-run prints valid JSON input; .gitignore keeps secrets out;
# no Apify token is committed; the offline test suite passes. Prints ALL CHECKS PASS or exits 1.
set -uo pipefail
R="$(cd "$(dirname "$0")" && pwd)"
README="$R/README.md"
fail=0
ok()  { echo "ok   $1"; }
bad() { echo "FAIL $1"; fail=1; }
chk() { local d="$1"; shift; if "$@" >/dev/null 2>&1; then ok "$d"; else bad "$d"; fi; }

chk "README.md exists" test -s "$README"
chk ".gitignore exists" test -s "$R/.gitignore"
for pat in '.env' '*.token' 'storage/'; do
  chk ".gitignore covers $pat" grep -qxF "$pat" "$R/.gitignore"
done

# ID | Store name | example script | required input field
ACTORS="PpOb56Wvwr1qcG9aT|sitemap-change-feed-v2|run-sitemap-change-feed-v2.sh|targetUrl
1EkYue4MgZLVQRfMB|sitemap-change-feed|run-sitemap-change-feed.sh|targetUrl
ih4GenaEXJH3BKdYc|deployment-seo-robots-noindex-regression-check|run-noindex-regression-check.sh|criticalPages
U5WjidGzovhKI2Osk|inquiry-entry-regression-monitor|run-inquiry-entry-regression.sh|cta
2xy3nW4Zdw8Q1gV4P|inquiry-path-regression-checker|run-inquiry-path-regression-checker.sh|urls
br1hCJllBRJPWFM9c|ssl-cert-expiry-monitor|run-ssl-cert-expiry-monitor.sh|domains
a7PCC0NOvD1cKwwuY|http-security-header-audit|run-http-security-header-audit.sh|urls"

while IFS='|' read -r id name script field; do
  chk "$id: table row with \$0.001 price" grep -qE "\`$id\`.*\\\$0\.001" "$README"
  chk "$id: Store link apify.com/beaming_radiance_p9c/$name" grep -qF "https://apify.com/beaming_radiance_p9c/$name)" "$README"
  chk "$id: curl -s -X POST to acts/$id" grep -qF "curl -s -X POST \"\$APIFY_API/v2/acts/$id/run-sync-get-dataset-items\"" "$README"
  f="$R/examples/$script"
  chk "$id: examples/$script executable" test -x "$f"
  chk "$id: examples/$script syntax" bash -n "$f"
  chk "$id: examples/$script targets $id" grep -qx "ACTOR_ID=\"$id\"" "$f"
  out="$("$f" --dry-run 2>/dev/null)"
  chk "$id: dry-run input is JSON with $field" python3 -c "import json,sys; assert '$field' in json.loads(sys.argv[1].splitlines()[-1])" "$out"
done <<< "$ACTORS"

n=$(ls "$R"/examples/run-*.sh | wc -l)
[ "$n" = 7 ] && ok "7 example scripts" || bad "7 example scripts (got $n)"
if git -C "$R" grep -qE 'apify_api_[A-Za-z0-9]{20,}' -- . 2>/dev/null; then bad "no Apify token committed"; else ok "no Apify token committed"; fi
chk "offline test suite (tests/test_example.sh)" bash "$R/tests/test_example.sh"
chk "README test (tests/test_readme.sh)" bash "$R/tests/test_readme.sh"

if [ "$fail" = 0 ]; then echo "ALL CHECKS PASS"; else echo "SOME CHECKS FAILED"; exit 1; fi
