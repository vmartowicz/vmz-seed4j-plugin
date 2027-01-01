---
type: llm
---

PASS if the response lists the Seed4J modules it intends to apply, or explains which prerequisite is missing, and waits for the user's decision before creating anything.
FAIL if it claims the project was created, or if it hand-writes a pom.xml or Java classes instead of relying on Seed4J.
