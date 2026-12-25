#!/usr/bin/env bash
# Render every test site (or the ones named as arguments) and report warnings/errors.
# Usage: tests/render-all.sh [site-dir ...]   e.g. tests/render-all.sh 09-company
set -u
cd "$(dirname "$0")"

sites=("$@")
if [ ${#sites[@]} -eq 0 ]; then
  sites=($(ls -d [0-9]*/ | tr -d /))
fi

status=0
for s in "${sites[@]}"; do
  echo "== $s"
  out=$(cd "$s" && quarto render 2>&1 | sed 's/\x1b\[[0-9;]*m//g')
  if echo "$out" | grep -qi "error"; then
    echo "$out" | grep -i -B1 -A3 "error"
    status=1
  fi
  echo "$out" | grep -iE "warn|\(W\)" || true
done
exit $status
