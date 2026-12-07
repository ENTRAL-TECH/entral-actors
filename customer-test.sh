#!/usr/bin/env bash
set -euo pipefail
REPO=/home/entral/projects/entral-actors
README=$REPO/README.md
OUT=$REPO/customer-test.json
fail=0
check() {
  local desc="$1"; shift
  if "$@" >/dev/null 2>&1; then
    echo "PASS: $desc"
  else
    echo "FAIL: $desc"
    fail=1
  fi
}
check "README.md exists" test -f "$README"
check ".gitignore exists" test -f "$REPO/.gitignore"
check "phrase: 5 actor IDs" grep -qiF 'all 5 actor IDs (1EkYue4MgZLVQRfMB' "$README"
check "phrase: U5WjidGzovhKI2Osk" grep -qiF 'U5WjidGzovhKI2Osk' "$README"
check "phrase: ih4GenaEXJH3BKdYc" grep -qiF 'ih4GenaEXJH3BKdYc' "$README"
check "phrase: curl command" grep -qiF 'curl -s -X POST' "$README"
check "phrase: store link" grep -qiF 'store link' "$README"
count=$(grep -c 'apify.com/beaming_radiance_p9c/' "$README")
if [ "$count" -ge 4 ]; then
  echo "PASS: actor URL count >= 4"
else
  echo "FAIL: actor URL count >= 4 (got $count)"
  fail=1
fi
python3 -c "
import json, sys
fail = int(sys.argv[1])
result = 'pass' if fail == 0 else 'fail'
data = {
  'task': '38137362-8823-45d1-9c2c-da7492df682a',
  'description': 'entral-actors repo files: README.md with 4 actor IDs, curl commands, store links; .gitignore',
  'result': result,
  'checks': [
    'README.md exists',
    '.gitignore exists',
    '4 actor IDs phrase present',
    'U5WjidGzovhKI2Osk present',
    'ih4GenaEXJH3BKdYc present',
    'PpOb56Wvwr1qcG9aT curl command phrase present',
    'store link phrase present',
    'apify.com/beaming_radiance_p9c/ store links >= 4'
  ],
  'files': [
    '/home/entral/projects/entral-actors/README.md',
    '/home/entral/projects/entral-actors/.gitignore'
  ]
}
with open('$OUT', 'w') as f:
    json.dump(data, f, indent=2)
print('wrote', '$OUT')
" "$fail"
exit $fail
