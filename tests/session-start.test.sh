#!/usr/bin/env bash
# Tests hooks/session-start.sh on sample projects. Usage: bash tests/session-start.test.sh

set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
failures=0

mkdir -p "$WORK/bin" "$WORK/home"
printf '#!/bin/sh\nexit 0\n' > "$WORK/bin/seed4j"
chmod +x "$WORK/bin/seed4j"

new_project() {
  PROJECT=$(mktemp -d "$WORK/project.XXXXXX")
}

run_hook() {
  OUTPUT=$(cd "$PROJECT" && HOME="$WORK/home" PATH="$WORK/bin:$PATH" bash "$ROOT/hooks/session-start.sh")
}

expect() {
  if [[ "$OUTPUT" == *"$2"* ]]; then echo "ok   $1"; else echo "FAIL $1: expected '$2'"; failures=$((failures + 1)); fi
}

reject() {
  if [[ "$OUTPUT" != *"$2"* ]]; then echo "ok   $1"; else echo "FAIL $1: unexpected '$2'"; failures=$((failures + 1)); fi
}

new_project
run_hook
reject "empty directory: no Seed4J project" "Seed4J project detected"
reject "empty directory: no ai-context" "ai-context applied"
expect "empty directory: suggests the Claude Code skill" "seed4j skill install --claude"

# Format written by the Seed4J engine: one file per module, a space before the colon.
new_project
mkdir -p "$PROJECT/.seed4j/modules"
echo '{ "module" : "maven-java", "properties" : { "packageName" : "com.acme.old" } }' > "$PROJECT/.seed4j/modules/20260101100000000-maven-java.json"
echo '{ "module" : "ai-context", "properties" : { "packageName" : "com.acme.shop" } }' > "$PROJECT/.seed4j/modules/20260102100000000-ai-context.json"
run_hook
expect "one file per module: ai-context detected" "ai-context applied"
expect "one file per module: latest base package" "Base package: com.acme.shop"

# Same files once formatted by Prettier.
new_project
mkdir -p "$PROJECT/.seed4j/modules"
echo '{ "module": "ai-context" }' > "$PROJECT/.seed4j/modules/20260102100000000-ai-context.json"
run_hook
expect "formatted file: ai-context detected" "ai-context applied"

new_project
mkdir -p "$PROJECT/.seed4j/modules"
echo '{"actions":[{"module":"ai-context","properties":{"packageName":"com.acme.legacy"}}]}' > "$PROJECT/.seed4j/modules/history.json"
run_hook
expect "legacy history.json: ai-context detected" "ai-context applied"
expect "legacy history.json: base package" "Base package: com.acme.legacy"

new_project
mkdir -p "$PROJECT/.seed4j/modules"
echo '{ "module" : "ai-context-extra" }' > "$PROJECT/.seed4j/modules/20260102100000000-ai-context-extra.json"
run_hook
reject "similar slug: not taken for ai-context" "ai-context applied"

new_project
mkdir -p "$PROJECT/.claude/skills/seed4j-cli"
touch "$PROJECT/.claude/skills/seed4j-cli/SKILL.md"
run_hook
expect "skill in .claude: found" "installed for Claude Code"
reject "skill in .claude: no install suggestion" "not installed"

new_project
mkdir -p "$PROJECT/.agents/skills/seed4j-cli"
touch "$PROJECT/.agents/skills/seed4j-cli/SKILL.md"
run_hook
expect "skill in .agents: path given" "read .agents/skills/seed4j-cli/SKILL.md"

new_project
mkdir -p "$PROJECT/src/test/java/com/acme"
touch "$PROJECT/src/test/java/com/acme/HexagonalArchTest.java"
run_hook
expect "HexagonalArchTest detected" "hexagonal architecture is enforced"

[ "$failures" -eq 0 ] || { echo "$failures failure(s)"; exit 1; }
