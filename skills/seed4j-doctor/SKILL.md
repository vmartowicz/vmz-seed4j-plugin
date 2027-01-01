---
name: seed4j-doctor
description: Diagnose a Seed4J setup without changing anything - Java, seed4j-cli version and channel, installed skills, applied modules, gaps with the stack defaults. Use when a Seed4J command fails, when the user asks for a check-up, or before upgrading the CLI.
---

# Seed4J doctor

Read-only. Never install, update, apply or edit anything from this skill: report, then let the user decide.

## 1. Collect

Run the bundled script from the project directory:

```bash
bash "${CLAUDE_PLUGIN_ROOT}/skills/seed4j-doctor/scripts/doctor.sh"
```

It prints one `key: value` line per fact. It starts a JVM to read the CLI version, which takes a few seconds.

## 2. Interpret

| Fact | Problem when | Advice |
| --- | --- | --- |
| `java` | Missing or below 25 | The CLI needs Java 25+ first on the `PATH`. Generated projects have their own requirement |
| `seed4j` | `missing` | `npm install -g seed4j-cli` |
| `seed4j` and `latest` | Different versions | Update the CLI, then refresh its skill. On the experimental channel, compare with `experimental` |
| `skill` | `none`, or `agents` only | `seed4j skill install --claude` (CLI 1.1.0+) |
| `worktree` | `dirty` | Commit or stash before applying modules |
| `duplicated modules` | Not `none` | Modules applied several times: usually harmless, worth mentioning |

Then compare `modules` with [the stack defaults](../seed4j/references/stack-defaults.md). A difference is not an error:
list it as a choice made by the project. Point out real gaps only, for example business code without `java-archunit`, or a
frontend without an E2E module, and never more than three.

## 3. Report

Start with one sentence: ready, or blocked by what. Then a short table of the problems found with the command that fixes
each one. Skip what is fine.
