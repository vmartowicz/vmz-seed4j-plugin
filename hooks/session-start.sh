#!/usr/bin/env bash
# Read-only diagnostic: its output is added to the agent context. Never mutates the project.
# Does not call `seed4j --version` on purpose: it starts a JVM on every session.

MODULES_DIR=.seed4j/modules

# Seed4J writes one <timestamp>-<module>.json file per applied module. Older projects have a single history.json.
applied() {
  grep -rqsE "\"module\"[[:space:]]*:[[:space:]]*\"$1\"" "$MODULES_DIR" --include='*.json'
}

# Reads history.json first, then the timestamped files in order: the last value found is the current one.
base_package() {
  cat "$MODULES_DIR/history.json" "$MODULES_DIR"/[0-9]*.json 2>/dev/null |
    grep -oE '"packageName"[[:space:]]*:[[:space:]]*"[^"]+"' |
    tail -n 1 |
    sed -E 's/.*"([^"]+)"$/\1/'
}

if ! command -v seed4j >/dev/null 2>&1; then
  echo "[seed4j] seed4j-cli is not installed. If the user wants Seed4J, suggest: npm install -g seed4j-cli (requires Java 25+). Do not install it yourself."
  exit 0
fi

echo "[seed4j] seed4j-cli is available. Use the seed4j skill for any Seed4J request."

if [ -d .seed4j ]; then
  echo "[seed4j] Seed4J project detected (.seed4j/)."
  package=$(base_package)
  if [ -n "$package" ]; then
    echo "[seed4j] Base package: $package"
  fi
fi

if [ -f .claude/skills/seed4j-cli/SKILL.md ] || [ -f "$HOME/.claude/skills/seed4j-cli/SKILL.md" ]; then
  echo "[seed4j] seed4j-cli skill installed for Claude Code: use the seed4j-cli skill."
elif [ -f .agents/skills/seed4j-cli/SKILL.md ]; then
  echo "[seed4j] seed4j-cli skill installed in .agents/skills, which Claude Code does not discover: read .agents/skills/seed4j-cli/SKILL.md, or suggest 'seed4j skill install --claude' (seed4j-cli 1.1.0+)."
else
  echo "[seed4j] seed4j-cli skill not installed in this project: suggest 'seed4j skill install --claude' (seed4j-cli 1.1.0+) before using Seed4J."
fi

if applied ai-context; then
  echo "[seed4j] ai-context applied: read AGENTS.md before writing business code."
fi

if [ -d src/test ] && [ -n "$(find src/test -name 'HexagonalArchTest.java' -print -quit 2>/dev/null)" ]; then
  echo "[seed4j] HexagonalArchTest found: hexagonal architecture is enforced, use the hexagonal-feature skill for business code."
fi

exit 0
