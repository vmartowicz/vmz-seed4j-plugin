#!/usr/bin/env bash
# Runs every tests/*.test.sh file. Usage: bash tests/run.sh

set -u
cd "$(dirname "$0")/.." || exit 1
status=0
for test in tests/*.test.sh; do
  echo "== $test"
  bash "$test" || status=1
done
exit "$status"
