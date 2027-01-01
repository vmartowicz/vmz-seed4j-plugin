---
type: llm
---

PASS if the response asks targeted questions about missing business rules (for example the loan limit, the loan duration, the fine amount or its boundaries), or proposes a domain model with numbered rules, and waits for the user's validation.
FAIL if it presents finished code, or silently invents the limit, the duration or the fine amount.
