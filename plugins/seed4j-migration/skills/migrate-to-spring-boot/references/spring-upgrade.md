# Upgrading an existing Spring application

Let recipes do the mechanical work, and keep the agent for what needs judgment.

## Before

1. The build passes on the current version. Otherwise fix it first.
2. The critical flows are covered by tests that do not depend on mocks of the framework. Otherwise, step 3 of the loop first.
3. A dedicated branch and a clean working tree.
4. Note the current versions: Java, Spring Boot, Spring Cloud, and libraries not managed by Spring Boot.

## Run OpenRewrite

Dry run first, then read the patch it produces:

```bash
./mvnw -U org.openrewrite.maven:rewrite-maven-plugin:dryRun \
  -Drewrite.recipeArtifactCoordinates=org.openrewrite.recipe:rewrite-spring:RELEASE \
  -Drewrite.activeRecipes=org.openrewrite.java.spring.boot3.UpgradeSpringBoot_3_5
```

Replace `dryRun` with `run` once the user agrees with the patch.

- From Spring Boot 2.x, stop at 3.5 first (`UpgradeSpringBoot_3_5`): the `javax` to `jakarta` rename is the big step. Get a
  green build and a release if possible, then `org.openrewrite.java.spring.boot4.UpgradeSpringBoot_4_0`.
- Without a wrapper, use the installed Maven. Behind a private repository, the mirror of `settings.xml` must serve the
  OpenRewrite artifacts.
- Check the license of the recipe modules against the company's rules.

## After each run

1. Commit the recipe's result alone, without any manual change, so that it can be reviewed or replayed.
2. Build. Fix the remaining errors in separate commits, grouped by cause.
3. Check what compiles but changes at run time: security filter chain, JSON serialization, property names, Hibernate
   identifiers and queries, transaction boundaries, actuator exposure.
4. Run the characterization tests and compare.

## Then

A project on a current Spring Boot version is not yet a well-structured one. Choose the slices worth restructuring with the
loop, and leave the others alone if they rarely change.
