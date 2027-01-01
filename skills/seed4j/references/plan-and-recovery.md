# Plan file and recovery

Complements the `seed4j-cli` skill, which stays the authority on `apply`, `apply-set` and their options.

## Before applying

1. The working tree is clean (`git status --porcelain` prints nothing). Otherwise ask the user to commit or stash: Seed4J
   commits could include their changes.
2. On an existing project, propose a dedicated branch (`seed4j/<capability>`). Seed4J creates one commit per module, so
   the whole change can be reviewed, or dropped with the branch.
3. Note the starting commit: `git rev-parse HEAD`.

## Plan file

Once the user validated the plan, and only if they want to keep it, record it after the modules are applied, in
`documentation/seed4j-plan.md`, newest first:

```markdown
## 2027-01-15: PostgreSQL persistence

| Module | Why | Origin | Alternatives |
| --- | --- | --- | --- |
| `datasource-postgresql` | Requested | User request | `datasource-mysql`, `datasource-mariadb` |
| `jpa-postgresql` | Data access | Plugin default | `jooq-postgresql` |
| `liquibase` | Schema migrations | Plugin default | `flyway` |

Parameters set by the agent: none.
```

The file explains choices. The applied modules remain those recorded in `.seed4j/modules/`.

## When `apply-set` fails

`apply-set` is sequential, not atomic, and never rolls back. Read the exit code first.

| Exit code | Meaning | What to do |
| --- | --- | --- |
| `2` | Invalid usage or preflight, nothing changed | Fix the reported problems, plan again |
| `1` with `PARTIAL_FAILURE` | Modules before the failure are applied, the failed one is in an unknown state, later ones are skipped | Recovery below |
| `1` without a module summary | Unexpected failure before execution | Report the message, check `git status` |

Recovery:

1. Don't run the command again yet.
2. Inspect: `git status`, `git log <starting commit>..HEAD --oneline`, and the latest files in `.seed4j/modules/`.
3. Tell the user which modules succeeded, which one failed and why, and which files the failed module left behind.
4. Offer the options, and wait for their choice:
   - fix the cause, discard the leftovers of the failed module, then apply it and the remaining modules;
   - keep the modules already applied and stop there;
   - go back to the starting commit.
5. Discarding files and resetting a branch delete work: show exactly what would be lost before doing it.
