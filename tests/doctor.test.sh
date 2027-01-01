#!/usr/bin/env bash
# Tests skills/seed4j-doctor/scripts/doctor.sh. Usage: bash tests/doctor.test.sh

set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
failures=0

mkdir -p "$WORK/bin" "$WORK/home" "$WORK/project/.seed4j/modules"
printf '#!/bin/sh\necho "Seed4J CLI v1.1.0"\necho "Seed4J version: 2.4.0"\n' > "$WORK/bin/seed4j"
printf '#!/bin/sh\necho 1.1.0\n' > "$WORK/bin/npm"
chmod +x "$WORK/bin/seed4j" "$WORK/bin/npm"
echo '{ "module" : "init" }' > "$WORK/project/.seed4j/modules/20260101100000000-init.json"
echo '{ "module": "init" }' > "$WORK/project/.seed4j/modules/20260102100000000-init.json"
echo '{ "module" : "maven-java" }' > "$WORK/project/.seed4j/modules/20260103100000000-maven-java.json"

OUTPUT=$(cd "$WORK/project" && HOME="$WORK/home" PATH="$WORK/bin:$PATH" bash "$ROOT/skills/seed4j-doctor/scripts/doctor.sh")

expect() {
  if grep -qxF "$1" <<< "$OUTPUT"; then echo "ok   $1"; else echo "FAIL expected line: $1"; failures=$((failures + 1)); fi
}

expect "seed4j: 1.1.0"
expect "engine: 2.4.0"
expect "channel: stable"
expect "latest: 1.1.0"
expect "skill: none"
expect "worktree: not a Git repository"
expect "modules (2): init maven-java "
expect "duplicated modules: init "

[ "$failures" -eq 0 ] || { echo "$OUTPUT"; echo "$failures failure(s)"; exit 1; }
