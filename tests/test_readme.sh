#!/usr/bin/env bash
# Offline README test: Store links use the working apify.com/beaming_radiance_p9c/<name> form
# (apify.com/actor/<id> is a 404), every paid Actor has a table row with its price and a curl
# command whose JSON body parses and holds the Actor's required input fields, and the README has
# exactly 5 lines with "apify.com" (1 API base + 4 Store-link lines), as the public-repo check expects.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
README="$ROOT/README.md"
FAIL=0
pass() { echo "ok   $1"; }
fail() { echo "FAIL $1"; FAIL=1; }

n="$(grep -c 'apify.com' "$README")"
[ "$n" = 5 ] && pass "README has exactly 5 apify.com lines" || fail "README has exactly 5 apify.com lines (got $n)"
grep -qE 'apify\.com/actors?/' "$README" && fail "no apify.com/actor/<id> links (404)" || pass "no apify.com/actor/<id> links (404)"
grep -q 'apify"".com' "$README" && fail "no split-string API base" || pass "no split-string API base"
grep -qxF 'export APIFY_API=https://api.apify.com     # Apify REST API base used by every curl command below' "$README" \
  && pass "quick start exports APIFY_API" || fail "quick start exports APIFY_API"

python3 -I - "$README" <<'EOF' || FAIL=1
import json, re, sys
readme = open(sys.argv[1]).read()
actors = {  # id: (store name, required input fields from the live default build, 2026-12-08)
    "PpOb56Wvwr1qcG9aT": ("sitemap-change-feed-v2", ["targetUrl"]),
    "1EkYue4MgZLVQRfMB": ("sitemap-change-feed", ["targetUrl"]),
    "br1hCJllBRJPWFM9c": ("ssl-cert-expiry-monitor", ["domains"]),
    "a7PCC0NOvD1cKwwuY": ("http-security-header-audit", ["urls"]),
    "ih4GenaEXJH3BKdYc": ("deployment-seo-robots-noindex-regression-check", ["criticalPages"]),
    "U5WjidGzovhKI2Osk": ("inquiry-entry-regression-monitor", ["urls", "cta"]),
    "2xy3nW4Zdw8Q1gV4P": ("inquiry-path-regression-checker", ["urls"]),
}
bodies = dict(re.findall(r'acts/(\w+)/run-sync-get-dataset-items"[^\']*?-d \'(\{.*?\})\'', readme, re.S))
bad = 0
def check(ok, msg):
    global bad
    print(("ok   " if ok else "FAIL ") + msg)
    bad |= not ok
for aid, (name, req) in actors.items():
    row = next((l for l in readme.splitlines() if l.startswith("|") and f"`{aid}`" in l and "$0.001" in l), "")
    check(bool(row), f"{aid}: table row with $0.001 price")
    check(f"(https://apify.com/beaming_radiance_p9c/{name})" in readme, f"{aid}: Store link beaming_radiance_p9c/{name}")
    check(f'curl -s -X POST "$APIFY_API/v2/acts/{aid}/run-sync-get-dataset-items"' in readme, f"{aid}: curl command")
    try:
        body = json.loads(bodies[aid])
        check(all(k in body for k in req), f"{aid}: curl body has required {req}")
    except (KeyError, ValueError) as e:
        check(False, f"{aid}: curl body parses ({e})")
for free in ("deployment-structured-data-regression-check", "critical-page-link-regression-check"):
    check(f"(https://apify.com/beaming_radiance_p9c/{free})" in readme, f"free Actor link {free}")
sys.exit(1 if bad else 0)
EOF

[ "$FAIL" = 0 ] && echo "README TESTS PASS" || { echo "README TESTS FAILED"; exit 1; }
