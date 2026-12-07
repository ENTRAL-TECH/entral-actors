#!/usr/bin/env bash
# Offline test of example.sh: a stub `curl` on PATH plays the Apify API
# (start run -> RUNNING -> SUCCEEDED -> dataset items). No token, no network.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
FAIL=0
pass() { echo "ok   $1"; }
fail() { echo "FAIL $1"; FAIL=1; }

mkdir -p "$TMP/bin"
cat > "$TMP/bin/curl" <<'STUB'
#!/usr/bin/env bash
# Log the call, answer like api.apify.com would.
echo "$*" >> "$STUB_LOG"
url=""; out=""; prev=""
for a in "$@"; do case "$a" in http*) url="$a";; esac; [ "$prev" = "-o" ] && out="$a"; prev="$a"; done
case "$url" in
  */acts/*/run-sync-get-dataset-items*)
    if [ "${STUB_SYNC_STATUS:-201}" = 201 ]; then
      echo '[{"url":"https://example.com/","ok":true}]' > "$out"
    else
      echo '{"error":{"type":"user-or-token-not-found"}}' > "$out"
    fi
    printf '%s' "${STUB_SYNC_STATUS:-201}" ;;
  */acts/*/runs)
    echo '{"data":{"id":"RUN123","status":"READY","defaultDatasetId":"DS456"}}' ;;
  */actor-runs/RUN123)
    n=$(cat "$STUB_STATE" 2>/dev/null || echo 0); echo $((n+1)) > "$STUB_STATE"
    if [ "$n" -lt 1 ]; then s=RUNNING; else s="${STUB_FINAL:-SUCCEEDED}"; fi
    echo "{\"data\":{\"id\":\"RUN123\",\"status\":\"$s\",\"defaultDatasetId\":\"DS456\"}}" ;;
  */datasets/DS456/items*)
    echo '[{"url":"https://www.redhat.com/en","status":"NEW","previousLastmod":null,"currentLastmod":"2026-12-01"}]' ;;
  *) echo '{"error":{"type":"not-found"}}' ;;
esac
STUB
chmod +x "$TMP/bin/curl"

export PATH="$TMP/bin:$PATH" STUB_LOG="$TMP/calls.log" STUB_STATE="$TMP/state" POLL_SECONDS=0

# 1. Executable
[ -x "$ROOT/example.sh" ] && pass "example.sh is executable" || fail "example.sh is executable"

# 2. Full run prints the dataset JSON on stdout and exits 0
if APIFY_TOKEN=test-token "$ROOT/example.sh" sitemap-v2 > "$TMP/out.json" 2> "$TMP/err.txt"; then
  pass "run exits 0 on SUCCEEDED"
else
  fail "run exits 0 on SUCCEEDED ($(tail -n 3 "$TMP/err.txt"))"
fi
python3 -c 'import json,sys; r=json.load(open(sys.argv[1])); assert r[0]["url"]=="https://www.redhat.com/en" and r[0]["status"]=="NEW"' "$TMP/out.json" \
  && pass "stdout is the dataset JSON" || fail "stdout is the dataset JSON"
grep -q 'acts/PpOb56Wvwr1qcG9aT/runs' "$TMP/calls.log" && pass "POSTs to the PpOb56Wvwr1qcG9aT run endpoint" || fail "POST endpoint"
grep -q '"targetUrl"' "$TMP/calls.log" && pass "sends targetUrl input" || fail "sends targetUrl input"
grep -q 'Authorization: Bearer test-token' "$TMP/calls.log" && pass "token sent as Bearer header" || fail "Bearer header"
grep -q 'token=' "$TMP/calls.log" && fail "token must not be in the URL" || pass "token not in the URL"
[ "$(grep -c 'actor-runs/RUN123' "$TMP/calls.log")" -ge 2 ] && pass "polls until finished" || fail "polls until finished"

# 3. Every actor alias maps to its ID and input field
for spec in "sitemap:1EkYue4MgZLVQRfMB:targetUrl" "noindex:ih4GenaEXJH3BKdYc:criticalPages" \
            "inquiry:U5WjidGzovhKI2Osk:urls" "sitemap-v2:PpOb56Wvwr1qcG9aT:targetUrl"; do
  IFS=: read -r alias id field <<< "$spec"
  out="$("$ROOT/example.sh" --dry-run "$alias" 2>/dev/null)"
  case "$out" in *"acts/$id/runs"*"\"$field\""*) pass "dry-run $alias -> $id ($field)";; *) fail "dry-run $alias";; esac
done

# 3b. examples/run-*.sh: one self-contained script per actor (bash + curl only)
for spec in "run-sitemap-change-feed-v2.sh PpOb56Wvwr1qcG9aT targetUrl" \
            "run-sitemap-change-feed.sh 1EkYue4MgZLVQRfMB targetUrl" \
            "run-noindex-regression-check.sh ih4GenaEXJH3BKdYc criticalPages" \
            "run-inquiry-entry-regression.sh U5WjidGzovhKI2Osk urls" \
            "run-inquiry-path-regression-checker.sh 2xy3nW4Zdw8Q1gV4P urls" \
            "run-http-security-header-audit.sh a7PCC0NOvD1cKwwuY urls" \
            "run-ssl-cert-expiry-monitor.sh br1hCJllBRJPWFM9c domains"; do
  set -- $spec; f="$ROOT/examples/$1"
  [ -x "$f" ] && pass "$1 executable" || fail "$1 executable"
  "$f" --dry-run | tail -n 1 | python3 -c "import json,sys; assert '$3' in json.load(sys.stdin)" \
    && pass "$1 default input is JSON with $3" || fail "$1 default input"
  : > "$TMP/calls.log"
  out="$(APIFY_TOKEN=t "$f" '{"x":1}' 2>/dev/null)"
  case "$out" in *'"url"'*) pass "$1 prints rows";; *) fail "$1 prints rows";; esac
  grep -q "acts/$2/run-sync-get-dataset-items.*Bearer t.*{\"x\":1}" "$TMP/calls.log" \
    && pass "$1 calls $2 with token and input" || fail "$1 request"
  STUB_SYNC_STATUS=401 APIFY_TOKEN=bad "$f" >/dev/null 2>&1 && fail "$1 API error exits 1" || pass "$1 API error exits 1"
  APIFY_TOKEN= "$f" >/dev/null 2>&1 && fail "$1 missing token rejected" || pass "$1 missing token rejected"
done
[ "$(ls "$ROOT"/examples/run-*.sh | wc -l)" = 7 ] && pass "exactly 7 example scripts" || fail "exactly 7 example scripts"

# 4. Failed run -> exit 1, rows still printed
rm -f "$TMP/state"
if STUB_FINAL=FAILED APIFY_TOKEN=t "$ROOT/example.sh" noindex > "$TMP/out2.json" 2>/dev/null; then
  fail "FAILED run exits non-zero"
else
  pass "FAILED run exits non-zero"
fi

# 5. Guard rails: no token, bad JSON, unknown actor
APIFY_TOKEN= "$ROOT/example.sh" >/dev/null 2>&1 && fail "missing token rejected" || pass "missing token rejected"
APIFY_TOKEN=t "$ROOT/example.sh" sitemap-v2 '{bad' >/dev/null 2>&1 && fail "bad JSON rejected" || pass "bad JSON rejected"
"$ROOT/example.sh" nope >/dev/null 2>&1 && fail "unknown actor rejected" || pass "unknown actor rejected"

[ "$FAIL" = 0 ] && echo "ALL PASSED" || { echo "SOME FAILED"; exit 1; }
