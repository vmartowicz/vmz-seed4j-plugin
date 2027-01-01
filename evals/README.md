# Evals

Each directory is one case for `claude plugin eval`: a realistic prompt and the checks applied to the answer, with and
without the plugin.

```bash
claude plugin eval . --max-cost-usd 10                       # whole suite
claude plugin eval . --case ignores-unrelated-bug --runs 1   # one case, one run
```

Runs call the model with your credentials and count against your usage. No case needs `Bash`: they check what the agent
decides, not what Seed4J generates.
