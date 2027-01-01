#!/usr/bin/env bash
# Tests scripts/check-catalog.mjs. Usage: bash tests/check-catalog.test.sh

# shellcheck disable=SC2016 # Markdown backticks are literal

set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
failures=0

check() {
  local name=$1 expected=$2
  shift 2
  node "$ROOT/scripts/check-catalog.mjs" "$@" > "$WORK/out" 2>&1
  local code=$?
  if [ "$code" -eq "$expected" ]; then echo "ok   $name"; else echo "FAIL $name: exit $code, expected $expected"; cat "$WORK/out"; failures=$((failures + 1)); fi
}

cat > "$WORK/catalog.txt" <<'LIST'
Available seed4j modules (3):
  Module            Dependencies  Description
  flyway            -             Add Flyway
  jooq-postgresql   -             Add jOOQ
  liquibase         -             Add Liquibase
LIST
printf '| Capability | Default | Alternatives | Why |\n| --- | --- | --- | --- |\n| Migrations | `liquibase` | `flyway` | `not-checked` |\n' > "$WORK/valid.md"
printf '| Migrations | `liquibase` | `removed-module` | |\n' > "$WORK/unknown.md"
printf '| Data access | `jooq-<database>` | | |\n' > "$WORK/expanded.md"
echo "unexpected output" > "$WORK/broken.txt"

check "known modules" 0 "$WORK/catalog.txt" "$WORK/valid.md"
check "unknown module" 1 "$WORK/catalog.txt" "$WORK/unknown.md"
check "expanded family with missing members" 1 "$WORK/catalog.txt" "$WORK/expanded.md"
check "unreadable catalog" 2 "$WORK/broken.txt" "$WORK/valid.md"
check "missing argument" 2

[ "$failures" -eq 0 ] || { echo "$failures failure(s)"; exit 1; }
