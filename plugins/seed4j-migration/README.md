# seed4j-migration

Companion of the `seed4j` plugin to move applications to Spring Boot, one business slice at a time. It depends on `seed4j`,
installed with it.

```text
/plugin marketplace add vmartowicz/vmz-seed4j-plugin
/plugin install seed4j-migration@seed4j-plugin
```

| Component | Role |
| --- | --- |
| Skill `migrate-to-spring-boot` | Chooses the path, then runs the loop: frame, map, secure, clarify, decide, implement, validate, switch |
| Agent `legacy-analyst` | Reads the legacy code and reports facts with their location. Read-only |
| Agent `characterization-tester` | Writes tests that record the current behavior, before any change |
| Agent `equivalence-checker` | Compares the old and new implementations of a slice |

The state lives in the `migration/` directory of the project, so that the work can resume in another session.
