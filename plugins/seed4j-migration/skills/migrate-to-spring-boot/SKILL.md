---
name: migrate-to-spring-boot
description: Move an application to Spring Boot with Seed4J, slice by slice, with characterization tests and business rules validated by the user. Use when the user wants to migrate, modernize or rewrite a legacy application, upgrade an old Spring application, or add a feature to a legacy system.
---

# Skill: move an application to Spring Boot

Work on one business slice at a time, from framing to switch-over. Never plan a big bang.

Two rules hold everywhere:

- no change to legacy behavior before tests record it;
- a behavior found in the code is a fact, not a requirement. Only the user decides whether it is wanted.

## 1. Resume or start

If `migration/slices.md` exists, read it, tell the user where the work stands, and continue from there.

Otherwise, choose the path:

| Situation | Path |
| --- | --- |
| New project | No legacy: go to the `seed4j` skill, this one adds nothing |
| Legacy already on Spring | [Upgrade in place](references/spring-upgrade.md), then the loop for the slices worth restructuring |
| Other legacy (Java EE, Struts, another language) | The loop, towards a new Seed4J project |
| New feature in a legacy system | Steps 1, 4, 5 and 6 of the loop, behind an anti-corruption layer |

Ask when the repository does not settle it. Then copy `${CLAUDE_PLUGIN_ROOT}/skills/migrate-to-spring-boot/assets/migration/` to
`migration/` in the repository the user chooses.

## 2. The loop

Each step has an exit condition. Don't start the next one before it is met.

| Step | Work | Exit condition |
| --- | --- | --- |
| 1. Frame | Goal, scope, measurable success, what is out of scope | The user validated `migration/README.md` |
| 2. Map | `legacy-analyst` on the area concerned, limited in time. List candidate slices | The user chose one slice |
| 3. Secure | `characterization-tester` at the edges of the slice | Tests pass on the legacy code, twice in a row |
| 4. Clarify | One file per rule. Separate what is observed from what is wanted | The user settled each difference |
| 5. Decide | Context boundaries, contracts, data ownership, coexistence, rollback. One ADR per structuring choice | The user validated them |
| 6. Implement | `seed4j` for the technical base, `hexagonal-feature` and `tdd-domain` for the business code | The full build passes |
| 7. Validate | `equivalence-checker` on the slice | No unexplained difference |
| 8. Switch | Route the traffic, watch, then delete the legacy code of the slice | The legacy code is gone |

A slice is finished at step 8, not at step 7: two live implementations cost more than one old one.

**Choosing a slice**: real business value, few incoming dependencies, data it can own. Start with a modest one: it proves the
chain. Avoid starting with authentication or the central entity everyone uses.

**Coexistence**: read [Strangler patterns](references/coexistence.md) at step 5.

## 3. Business rules

`migration/rules/RG-001.adoc`, one per rule, with its source in the legacy code (`file:line`), and two distinct statements:
observed and wanted. The identifier goes into the tests: `@Tag("RG-001")`.

Status: `to-confirm` until the user settles it, then `active`, or `retired` when the behavior is abandoned.

Ask about differences in small groups, with an example: "A return on day 14 is free in the code, but the help page says 15
days. Which one is right?"

If the project has `src/docs/asciidoc/_rules/`, move the confirmed rules there when the slice is switched.

## 4. Safety

- Production data: never copy it into the repository or a test. Ask for an anonymized sample.
- Never run a command against a production system. Prepare it, the user runs it.
- Deleting legacy code and removing tables are the user's decisions. Show what goes, and how to come back.
- Agents only report: verify their findings in the code before acting on them.

## 5. Report

Update `migration/slices.md` at the end of each step. Tell the user the step reached, what was decided, what blocks, and the
next step. Say plainly what was not tested.
