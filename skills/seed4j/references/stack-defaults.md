# Stack defaults

> This plugin's choice when several Seed4J modules provide the same capability. Checked against `seed4j-cli` 1.0.1
> (Seed4J 2.4.0, 183 modules).

## Rules

- A default chooses **which module** provides a capability the user asked for or that a requested module needs. It
  never adds a capability nobody asked for: no cache, messaging, CI, container image... "by default".
- Precedence: the user's explicit request, then a preference of the user (`~/.claude/CLAUDE.md`, memory) or of the
  project (`AGENTS.md`, `.seed4j/modules/history.json`), then this file.
- `seed4j list` stays the authority. A default missing from the active catalog is no default: ask the user. A visible
  family missing from this file: ask the user, and suggest adding it here.
- Every choice appears in the plan with its alternatives and its origin (see the `seed4j` skill).
- "Follows" rows are consequences of an earlier choice, not choices: pick the module matching it.

## Backend foundation

| Capability | Default | Alternatives | Why |
| --- | --- | --- | --- |
| Framework | Spring Boot (`spring-boot`) | `micronaut` | `java-archunit` and this plugin's conventions assume Spring |
| Build (`feature:java-build-tool`) | `maven-java` + `maven-wrapper` | `gradle-java` + `gradle-wrapper` | Several modules are Maven only: `liquibase-linter`, `openapi-contract`, `spring-boot-docker-compose`, `frontend-maven-plugin`, `protobuf-backwards-compatibility-check` |
| Server (`feature:spring-server`, `feature:spring-mvc-server`) | `spring-boot-mvc-empty` + `spring-boot-tomcat` | `spring-boot-webflux-empty` + `spring-boot-webflux-netty` | `spring-boot-jwt` and `spring-boot-oauth2` require Spring MVC |
| API documentation (`feature:springdoc`) | Follows the server: `springdoc-mvc-openapi` | `springdoc-webflux-openapi` | |
| BDD tests (`feature:spring-boot-cucumber`) | Follows the server: `spring-boot-cucumber-mvc` | `spring-boot-cucumber-webflux` | |
| Code coverage (`feature:code-coverage-java`) | `jacoco-with-min-coverage-check` | `jacoco` | The `tdd-domain` skill targets 100 % coverage |
| Parameters | `springConfigurationFormat=yaml`, `indentSize=2`, `endOfLine=lf`, `nodePackageManager=npm` | `properties`, `pnpm` | Seed4J defaults |

## Data

| Capability | Default | Alternatives | Why |
| --- | --- | --- | --- |
| Database (`feature:datasource`) | `datasource-postgresql` | `datasource-mysql`, `datasource-mariadb`, `datasource-mssql`; NoSQL `mongodb`, `cassandra`, `neo4j` | NoSQL only when asked |
| Data access (`feature:jpa-persistence`) | `jpa-<database>` | `jooq-<database>` | More modules build on JPA: `jpa-pagination`, `jpa-metamodel-generator`, `hibernate-2nd-level-cache`, `spring-boot-cucumber-jpa-reset` |
| Schema migrations | `liquibase` | `flyway` + `flyway-<database>` | Best tooled in Seed4J: `liquibase-linter`, `liquibase-async` |
| NoSQL migrations | Follows the database: `mongock`, `cassandra-migration`, `neo4j-migrations` | | |
| Cache | `caffeine-cache` | `spring-boot-cache`, `redis` | Fast local cache; `redis` when the cache must be shared between instances |
| JCache (`feature:jcache`) | `ehcache-java-config` | `ehcache-xml-config` | Only for `hibernate-2nd-level-cache`; Java configuration is checked at compile time |

## Security

| Capability | Default | Alternatives | Why |
| --- | --- | --- | --- |
| Authentication (`feature:authentication`) | `spring-boot-oauth2` (OIDC, Keycloak) | `spring-boot-jwt` (+ `spring-boot-jwt-basic-auth`), `spring-boot-oauth2-auth0`, `spring-boot-oauth2-okta` | Identity delegated to a standard provider. `spring-boot-jwt` for an API issuing its own tokens without an identity provider; Auth0 or Okta only when named |
| Authentication add-ons (`feature:cucumber-authentication`, springdoc, front) | Follow the authentication: `spring-boot-cucumber-oauth2-authentication`, `springdoc-oauth2`, `vue-oauth2-keycloak` / `angular-oauth2-keycloak` | JWT counterparts: `spring-boot-cucumber-jwt-authentication`, `springdoc-jwt`, `vue-jwt` / `angular-jwt` / `react-jwt` | |
| Authorization | `kipe-authorization`, `kipe-expression` when asked | | Add-ons, not competitors |

## Integration and operations

| Capability | Default | Alternatives | Why |
| --- | --- | --- | --- |
| Messaging | `spring-boot-kafka` | `spring-boot-pulsar` | Larger ecosystem |
| Container image | `jib` | `dockerfile-maven`, `dockerfile-gradle` | No Dockerfile to maintain, no Docker daemon needed to build |
| CI | From the git remote host: `github-actions-<build>` or `gitlab-ci-<build>` | The other one | No remote: GitHub Actions |
| Configuration and discovery | `consul` | `eureka-client`, `spring-cloud` (config client) | Configuration and discovery in one module |
| Cloud development environment | `github-codespaces` | `gitpod` | |
| License | **No default: ask** | `license-apache`, `license-mit` | A legal decision |

## Frontend

| Capability | Default | Alternatives | Why |
| --- | --- | --- | --- |
| Framework (`feature:client-core`) | `vue-core` | `angular-core`, `react-core`, `svelte-core`; server-side rendering `spring-boot-thymeleaf` (+ `thymeleaf-template`, `htmx-webjars` or `alpinejs-webjars`) | Most complete in Seed4J: `vue-pinia`, `vue-router`, `vue-i18next`, `vue-jwt`, `vue-oauth2-keycloak`. `react-core` has no OAuth2 module: with OAuth2 authentication, don't choose React without telling the user |
| Style library | `tikui` | `angular-tailwind` with Angular; `thymeleaf-template-tailwindcss` with Thymeleaf | Pattern library with CSS variables and a dark theme, for any `client-core` module. A company library wins when there is one |
| E2E tests | `playwright-e2e` | `cypress-e2e` | Multi-browser, faster |
| Component tests | `playwright-component-tests` | `cypress-component-tests` | One test tool with E2E. Trade-off: coverage merge (`cypress-merge-coverage`, `frontend-maven-plugin-merge-coverage`) exists for Cypress only |
| Architecture tests | `arch-unit-ts`, with Vue, React or Svelte | | Frontend counterpart of `java-archunit`. Not with Angular: its generated test fails on the missing `@` alias (Seed4J 2.4.0) |
| API contract | `openapi-contract` when the project has a backend and a frontend | | Both sides work from the same contract. Maven only |
| Internationalization | Follows the framework: `vue-i18next`, `angular-i18n`, `react-i18next` | | |
| Build integration | Follows the build: `frontend-maven-plugin` (+ `frontend-maven-plugin-cache`) | `node-gradle-plugin` | |

## Not covered

`feature:sample-schema` and the `sample-*` modules only serve Seed4J samples: never use them in a real project.
