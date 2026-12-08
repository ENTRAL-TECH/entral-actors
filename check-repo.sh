#!/usr/bin/env bash
# Verify the repo has the required files and they are non-empty.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

fail=0

check_file() {
  local f="$1"
  if [[ -s "$REPO_DIR/$f" ]]; then
    echo "OK  $f"
  else
    echo "MISSING or empty: $f"
    fail=1
  fi
}

check_file "README.md"
check_file ".gitignore"
check_file "examples/run_sitemap_change_feed.sh"

# Verify the example script is executable
if [[ -x "$REPO_DIR/examples/run_sitemap_change_feed.sh" ]]; then
  echo "OK  examples/run_sitemap_change_feed.sh is executable"
else
  echo "NOT executable: examples/run_sitemap_change_feed.sh"
  fail=1
fi

# Verify README mentions all 4 actor IDs
for id in 1EkYue4MgZLVQRfMB PpOb56Wvwr1qcG9aT ih4GenaEXJH3BKdYc U5WjidGzovhKI2Osk; do
  if grep -q "$id" "$REPO_DIR/README.md"; then
    echo "OK  README mentions actor $id"
  else
    echo "MISSING actor id in README: $id"
    fail=1
  fi
done

exit $fail
