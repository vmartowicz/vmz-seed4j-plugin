#!/usr/bin/env bash
# Read-only facts about a Seed4J setup, one "key: value" per line.

fact() { printf '%s: %s\n' "$1" "${2:-unknown}"; }

if command -v java >/dev/null 2>&1; then
  fact java "$(java -version 2>&1 | grep -m 1 ' version ')"
else
  fact java missing
fi

if command -v seed4j >/dev/null 2>&1; then
  version=$(seed4j --version 2>&1)
  fact seed4j "$(printf '%s\n' "$version" | grep -m 1 -oE 'CLI v.*' | sed 's/^CLI v//')"
  fact engine "$(printf '%s\n' "$version" | sed -n 's/^Seed4J version: //p')"
  # Only the experimental channel prints this line.
  channel=$(printf '%s\n' "$version" | sed -n 's/^Release channel: //p')
  fact channel "${channel:-stable}"
else
  fact seed4j missing
fi

if command -v npm >/dev/null 2>&1; then
  fact latest "$(npm view seed4j-cli dist-tags.latest 2>/dev/null)"
  fact experimental "$(npm view seed4j-cli dist-tags.experimental 2>/dev/null)"
fi

skills=""
[ -f .claude/skills/seed4j-cli/SKILL.md ] && skills="$skills claude"
[ -f "$HOME/.claude/skills/seed4j-cli/SKILL.md" ] && skills="$skills claude-global"
[ -f .agents/skills/seed4j-cli/SKILL.md ] && skills="$skills agents"
skills=${skills# }
fact skill "${skills:-none}"

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  if [ -z "$(git status --porcelain 2>/dev/null)" ]; then fact worktree clean; else fact worktree dirty; fi
else
  fact worktree "not a Git repository"
fi

if [ -d .seed4j/modules ]; then
  # One file per module, or a single history.json in older projects.
  modules=$(cat .seed4j/modules/*.json 2>/dev/null | grep -oE '"module"[[:space:]]*:[[:space:]]*"[^"]+"' | sed -E 's/.*"([^"]+)"$/\1/' | sort)
  fact "modules ($(printf '%s\n' "$modules" | sort -u | grep -c .))" "$(printf '%s\n' "$modules" | sort -u | tr '\n' ' ')"
  duplicated=$(printf '%s\n' "$modules" | uniq -d | tr '\n' ' ')
  fact "duplicated modules" "${duplicated:-none}"
else
  fact modules "not a Seed4J project"
fi
