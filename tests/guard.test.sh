#!/usr/bin/env bash
# Tests hooks/guard.mjs. Usage: bash tests/guard.test.sh

set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
failures=0

# check <name> <ask|silent> <tool> <key> <value> [<key> <value>...]
check() {
  local name=$1 expected=$2 output actual=silent
  shift 2
  output=$(node -e '
    const [tool, ...pairs] = process.argv.slice(1);
    const input = {};
    for (let i = 0; i < pairs.length; i += 2) input[pairs[i]] = pairs[i + 1];
    console.log(JSON.stringify({ tool_name: tool, tool_input: input }));
  ' "$@" | node "$ROOT/hooks/guard.mjs")
  [[ "$output" == *'"permissionDecision":"ask"'* ]] && actual=ask
  if [ "$actual" = "$expected" ]; then echo "ok   $name"; else echo "FAIL $name: $actual, expected $expected"; failures=$((failures + 1)); fi
}

check "apply" ask Bash command "seed4j apply init --project-name Shop"
check "apply-set after cd" ask Bash command "cd shop && seed4j apply-set init maven-java"
check "apply through npx" ask Bash command "npx --package seed4j-cli seed4j apply init"
check "apply after a plan" ask Bash command "seed4j apply init --plan && seed4j apply init"
check "apply on several lines" ask Bash command $'seed4j apply-set \\\n  init maven-java'
check "plan" silent Bash command "seed4j apply-set init maven-java --plan"
check "plan on several lines" silent Bash command $'seed4j apply-set init \\\n  --plan'
check "help" silent Bash command "seed4j apply init --help"
check "list" silent Bash command "seed4j list"
check "other command" silent Bash command "./mvnw clean verify"

mkdir -p "$WORK/src"
printf '<rule>\n<maximum>0</maximum>\n</rule>\n<dependency/>\n' > "$WORK/pom.xml"
touch "$WORK/src/HexagonalArchTest.java" "$WORK/src/Loan.java"
check "architecture test" ask Edit file_path "$WORK/src/HexagonalArchTest.java" old_string a new_string b
check "coverage threshold" ask Edit file_path "$WORK/pom.xml" old_string "<maximum>0</maximum>" new_string "<maximum>5</maximum>"
check "pom rewritten without threshold" ask Write file_path "$WORK/pom.xml" content "<dependency/>"
check "tests skipped" ask Edit file_path "$WORK/pom.xml" old_string "<a/>" new_string "<a/><skipTests>true</skipTests>"
check "dependency added next to a threshold" silent Edit file_path "$WORK/pom.xml" old_string "<maximum>0</maximum>" new_string $'<maximum>0</maximum>\n<dependency/>'
check "ordinary class" silent Edit file_path "$WORK/src/Loan.java" old_string a new_string b
check "file created" silent Write file_path "$WORK/src/checkstyle.xml" content "<module/>"

if echo "not json" | node "$ROOT/hooks/guard.mjs" > "$WORK/out" 2> /dev/null && [ ! -s "$WORK/out" ]; then echo "ok   invalid input ignored"; else echo "FAIL invalid input"; failures=$((failures + 1)); fi

[ "$failures" -eq 0 ] || { echo "$failures failure(s)"; exit 1; }
