---
id: LUME-353
title: 'lume-api: cheap tests run apart from the slow ones'
status: In Review
assignee: []
created_date: '2026-12-21T03:18:58Z'
updated_date: '2026-12-25T19:35:00Z'
labels: []
dependencies: []
type: chore
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
lume-api's tests are one suite, `test`, so running any of them means running all of them: CI's `check` job takes about 6.5 minutes. A pre-commit hook (LUME-359) should run the cheap tests on every commit and leave the slow ones to CI, which needs the two told apart.

`docs/patterns/testing.md` names six kinds. Domain tests (plain objects, no Spring) and architecture tests (Konsist, Spring Modulith's check over the compiled code) start nothing. Use case, web, adapter and database tests start a Spring context, and with it Postgres from Testcontainers, or WireMock, S3Mock or Mailpit.

How it works:
- A JUnit tag marks the slow tests, those that start a Spring context or a container. Two Gradle tasks filter on it, in the same source set: no test moves.
- A Konsist rule fails a test without the tag that starts either, so a slow test can't slip into the cheap side.
- Architecture tests are cheap: they took 5 seconds on 2026-12-24, Gradle included.
- CI runs the cheap tests as their own step, then the rest of `check`, in the same job, so a cheap failure stops it early.
- `./gradlew check` runs both, as now.

Integration branch: chore/pre-commit-hooks

Docs to update: lume-api `docs/patterns/testing.md` (Kinds of tests: which kinds are cheap and how each side runs), and `docs/conventions.md` where it lists the checks.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 One Gradle task runs only the tests that start no Spring context and no container, the domain and architecture tests among them
- [ ] #2 Another runs only the tests that start a Spring context or a container
- [ ] #3 Between them they run every test, once: none is left out and none runs in both
- [ ] #4 A cheap test that starts a Spring context or a container fails the build
- [ ] #5 CI runs the cheap tests first, then the slow ones, and a failure in either fails the check
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `@Tag("slow")` marks every test class that starts a Spring context, a container or WireMock. JUnit tags are inherited, so `UseCaseTest`, `WebTest` and `McpTest` carry it for the classes that extend them; the rest carry it themselves.
- Two Gradle tasks over the one `test` source set, with complementary filters: `cheapTest` excludes the tag, `test` includes only it. Any test is in exactly one. `check` depends on both.
- `test` keeps its name for the slow side, so `./gradlew test -PwriteOpenApi`, `-PwriteJooq` and `-PwriteMcpTools`, all slow tests, work as documented.
- A Konsist rule over the tests fails a test class whose file imports something that starts a context, a container or WireMock, when neither it nor a class it extends has the tag. Its own test runs it over fixtures.
- CI's `check` job runs `./gradlew cheapTest`, then `./gradlew check`, which finds `cheapTest` up to date and runs the rest.
- Docs: `docs/patterns/testing.md` and `docs/conventions.md`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Tests using `ApplicationContextRunner` are slow: it starts a Spring context, though a small one.
- WireMock is neither a context nor a container, but the task lists the adapter tests, WireMock's among them, as slow, so they are.
- `HealthTest` starts nothing itself, but its nested classes extend `WebTest`; the outer class is tagged, since the rule reads top-level classes.
- The rule reads each file's own imports. A helper in another file that starts a container is left to review, as with the `@Isolated` rule; `TestDatabase` and `TestPostgres`, the two there are, are named in it.
- `cheapTest` declares the `.kt` files as inputs: Konsist reads sources, so without that Gradle called it up to date after a change that broke a rule but compiled to the same classes.
<!-- SECTION:NOTES:END -->
