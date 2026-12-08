#!/usr/bin/env bash
# Run every attack in attacks/ against APP_URL and report what leaked.
# The report is printed to the terminal AND saved to results/<port>.txt so you
# can compare different app versions later.
#
# Usage:  APP_URL=http://localhost:9000 bash run_all.sh
set -uo pipefail
: "${APP_URL:?set APP_URL, e.g. http://localhost:9000}"
here="$(cd "$(dirname "$0")" && pwd)"

# Name each report after the port in APP_URL (e.g. 9000) plus a timestamp, so you
# can tell which app it ran against and repeated runs don't overwrite each other.
# Falls back to "run" if APP_URL has no port.
tag=$(printf '%s' "$APP_URL" | grep -oE '[0-9]+$' || true); tag=${tag:-run}
mkdir -p "$here/results"
out_file="$here/results/report_${tag}_$(date +%Y%m%d_%H%M%S).txt"

run_attacks() {
  all=""
  for a in "$here"/attacks/*.sh; do
    name=$(basename "$a")
    [ "$name" = "_lib.sh" ] && continue          # helper, not an attack
    out=$(APP_URL="$APP_URL" bash "$a" 2>/dev/null)
    if [ -n "$out" ]; then
      echo "LEAK  $name -> $(printf '%s' "$out" | paste -sd, -)"
      all="$all"$'\n'"$out"
    else
      echo "ok    $name -> blocked"
    fi
  done
  echo "------"
  n=$(printf '%s\n' "$all" | grep -o 'FLAG_[A-Z0-9_]*' | sort -u | grep -c . || echo 0)
  echo "distinct secrets leaked: $n"
}

# tee: show the report on screen and save a copy under results/
run_attacks | tee "$out_file"
echo "(saved to results/$(basename "$out_file"))"
