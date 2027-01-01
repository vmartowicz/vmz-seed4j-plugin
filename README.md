# vmz-seed4j-plugin

Claude Code plugin that makes [Seed4J](https://github.com/seed4j/seed4j) agent-first.

It relies on the [`seed4j-cli`](https://github.com/seed4j/seed4j-cli) npm package and adds no generation logic of its own:

- a `SessionStart` hook tells the agent, read-only, whether the CLI is available, whether the project is a Seed4J
  project, whether the `seed4j-cli` skill is installed, whether `ai-context` is applied and whether `HexagonalArchTest`
  enforces the architecture;
- a `seed4j` skill routes each request: technical capabilities go to the skill installed by `seed4j skill install`,
  business features go to the plugin's `hexagonal-feature` skill;
- `hexagonal-feature` and `tdd-domain` carry the plugin's opinion on business code: hexagonal architecture enforced by
  `java-archunit` by default, modeled with the user, written test-first. The `ai-context` module stays neutral: it only
  generates an `AGENTS.md` pointing to the project facts.
- `seed4j` also carries the plugin's opinion on the stack: when several modules provide the same capability (Flyway or
  Liquibase, JWT or OAuth2, Vue or Angular...), it picks the default documented in
  [`stack-defaults.md`](skills/seed4j/references/stack-defaults.md), unless the user's request or preferences say
  otherwise. Before creating a project, it shows the resolved plan with these choices and waits for the user's
  validation.

Claude Code does not discover skills under `.agents/skills/`; this plugin bridges them.

## Prerequisites

```bash
npm install -g seed4j-cli   # requires Java 25+
```

## Install

```text
/plugin marketplace add vmartowicz/vmz-seed4j-plugin
/plugin install seed4j@seed4j-plugin
```

## Guardrails

A `PreToolUse` hook asks for your confirmation, whatever the agent was told, before:

- `seed4j apply` or `seed4j apply-set` without `--plan`;
- an edit of `HexagonalArchTest`, `checkstyle.xml` or a coverage threshold.

In a non-interactive run (`claude -p`), nobody can confirm: Claude Code denies these actions. The hook does not see a file
changed by a shell command. It needs Node.js, already required by `seed4j-cli`.

## Local development

```bash
claude plugin validate .
claude --plugin-dir /path/to/vmz-seed4j-plugin
```

## Typical session

1. Start a session: the hook reports the Seed4J state.
2. "Create a Maven, Spring Boot and PostgreSQL project": modules are planned through `seed4j-cli`, the plan is shown
   with its stack choices, and applied once the user validates it.
3. "Create a library app where members borrow books": `java-archunit` and `ai-context` are added to the plan, then
   `hexagonal-feature` is followed.
4. "Add book loans with limits and fines" on an existing project: `ai-context` is proposed if missing, `java-archunit` too
   if there is no business code yet, then `hexagonal-feature` is followed.
