#!/usr/bin/env bash
# Tests the contrast check of the design-charter skill. Usage: bash tests/check-contrast.test.sh

set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
ASSETS="$ROOT/plugins/seed4j-front/skills/design-charter/assets"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
failures=0

check() {
  local name=$1 expected=$2 pattern=$3
  node "$ASSETS/check-contrast.mjs" "$WORK/design" > "$WORK/out" 2>&1
  local code=$?
  if [ "$code" -eq "$expected" ] && grep -q "$pattern" "$WORK/out"; then echo "ok   $name"; else echo "FAIL $name: exit $code"; cat "$WORK/out"; failures=$((failures + 1)); fi
}

cp -R "$ASSETS" "$WORK/design"
check "sample tokens pass in both themes" 0 "ok   dark: color.text on color.background "

sed -i.bak 's/{palette.brand-600}/{palette.neutral-300}/' "$WORK/design/tokens/light.tokens.json"
check "weak color is refused" 1 "FAIL light: color.text-on-primary on color.primary"

sed -i.bak 's/{palette.neutral-300}/{palette.missing}/' "$WORK/design/tokens/light.tokens.json"
check "broken alias is reported" 1 "Unknown token: palette.missing"

[ "$failures" -eq 0 ] || { echo "$failures failure(s)"; exit 1; }
