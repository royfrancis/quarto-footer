#!/usr/bin/env bash
# Build the website and all test sites into docs/. Stops at the first error.
# Usage: ./build-site.sh
set -euo pipefail
cd "$(dirname "$0")"

quarto render

rm -rf docs/tests
mkdir -p docs/tests
for dir in tests/[0-9]*/; do
  name=$(basename "$dir")
  echo "== $name"
  rm -rf "tests/$name/_site"
  (cd "tests/$name" && quarto render)
  cp -R "tests/$name/_site" "docs/tests/$name"
done
echo "Done. To see the website: python3 -m http.server -d docs"
