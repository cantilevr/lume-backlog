---
id: LUME-353
title: 'lume-api: cheap tests run apart from the slow ones'
status: Done
assignee: []
created_date: '2026-12-21T03:18:58Z'
updated_date: '2026-12-25T20:02:00Z'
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
- [x] #1 One Gradle task runs only the tests that start no Spring context and no container, the domain and architecture tests among them
- [x] #2 Another runs only the tests that start a Spring context or a container
- [x] #3 Between them they run every test, once: none is left out and none runs in both
- [x] #4 A cheap test that starts a Spring context or a container fails the build
- [x] #5 CI runs the cheap tests first, then the slow ones, and a failure in either fails the check
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `@IntegrationTest`, an annotation that carries the JUnit tag `integration`, marks every test class that starts a Spring context, a container or WireMock. Classes that extend a marked class are marked too, so `UseCaseTest`, `WebTest` and `McpTest` pass it to the classes that extend them; the rest carry it themselves.
- Two Gradle tasks over the one `test` source set, with complementary filters: `test` excludes the tag, `integrationTest` includes only it. Any test is in exactly one. `check` depends on both.
- The commands that write the committed files move with their tests: `./gradlew integrationTest -PwriteOpenApi`, `-PwriteJooq` and `-PwriteMcpTools`.
- A Konsist rule over the tests fails a test class whose file imports something that starts a context, a container or WireMock, when neither it nor a class it extends is marked. Its own test runs it over fixtures.
- CI's `check` job runs `./gradlew test`, then `./gradlew check`, which finds `test` up to date and runs the rest.
- Docs: `docs/patterns/testing.md`, `docs/conventions.md`, and the write commands wherever they are named.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The task's "cheap" tests are `test` and its "slow" ones `integrationTest`: named for what a test starts, not how long it takes, as agreed in review.
- Tests using `ApplicationContextRunner` are integration tests: it starts a Spring context, though a small one.
- WireMock is neither a context nor a container, but the task lists the adapter tests, WireMock's among them, as slow, so they are integration tests.
- `HealthTest` starts nothing itself, but its nested classes extend `WebTest`; the outer class is marked, since the rule reads top-level classes.
- The rule reads each file's own imports. A helper in another file that starts a container is left to review, as with the `@Isolated` rule; `TestDatabase` and `TestPostgres`, the two there are, are named in it.
- `test` declares the `.kt` files as inputs: Konsist reads sources, so without that Gradle called it up to date after a change that broke a rule but compiled to the same classes.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/154
<!-- SECTION:FINAL_SUMMARY:END -->
