---
name: ci-pipeline
description: Set up or extend the CI/CD pipeline of a Seed4J project on GitLab CI or GitHub Actions, from the modules already applied. Use when the user asks for a pipeline, a quality gate, an image build or a deployment job.
---

# Skill: CI/CD pipeline

Seed4J provides the starting point, this skill completes it. The pipeline runs the same commands as a developer does locally.

## 1. Choose the host

Use the git remote: `gitlab-ci-<build>` or `github-actions-<build>`. No remote: ask. Another CI server (Jenkins...) is in
place: ask whether to replace it, never run two pipelines silently.

If the module is not applied, plan it with the `seed4j` skill. It gives one job running the full build. Commit it before
changing anything, so that the additions can be reviewed on their own.

## 2. Propose the jobs

Look at `.seed4j/modules/` and the project files, and keep only the jobs that apply:

| Job | Runs | Condition |
| --- | --- | --- |
| Build and tests | Full build: unit, integration, architecture, style, coverage | Always |
| Frontend checks | `npm run lint`, `npm run test:coverage` | `client-core`, when the full build does not already run them |
| E2E | `npm run e2e:headless` against the started application | `playwright-e2e` or `cypress-e2e` |
| Quality | Sonar analysis and its quality gate | `sonarqube-*` |
| API contract | Backwards compatibility check | `openapi-backwards-compatibility-check` |
| Security | Secret detection, vulnerable dependencies, SBOM | On request |
| Image | Build and push | `jib`, or `dockerfile-*` |
| Deployment | Staging automatic, production manual | On request |

Show the list with the reason for each job, the variables to create and the expected triggers. Wait for the user's
validation.

## 3. Ask, never guess

- Deployment target, environments, and who may deploy to production.
- Image registry and naming.
- Runner constraints: private runners, no Docker, proxy, internal Maven or npm repository.
- For a regulated project: how long to keep the reports, and whether an approval is required before production.

## 4. Write

Start from the fragments in [GitLab CI](references/gitlab-ci.md) or [GitHub Actions](references/github-actions.md).

- No secret in the files. List the variables to create, with their scope and whether they are masked and protected.
- Use the wrapper (`./mvnw`, `./gradlew`), so that the build tool version is the project's.
- Fast jobs first. Cache dependencies only, never build results.
- Publish test reports even when the job fails.
- Build the image once, then promote the same image from one environment to the next.
- Never use `allow_failure` or `continue-on-error` to hide a failing check.

## 5. Check and report

Run locally the exact commands of each job where possible. Check the syntax with the host's own tool when it is available
(`glab ci lint`, `actionlint`), and say so when it was not.

Report the jobs, the variables the user must create, and what was not verified. A pipeline is only proven once it has run
on the host.
