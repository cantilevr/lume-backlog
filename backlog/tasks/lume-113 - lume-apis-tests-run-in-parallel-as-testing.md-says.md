---
id: LUME-113
title: lume-api's tests run in parallel, as testing.md says
status: Done
assignee: []
created_date: '2026-12-03T14:00:22Z'
updated_date: '2026-12-08T19:59:00Z'
labels: []
dependencies: []
type: chore
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
lume-api's docs/patterns/testing.md says tests run in parallel, kept apart by fresh ids and row-level security, and that a test moving TestClock is marked @Isolated so it runs alone. But src/test/resources/junit-platform.properties never turns JUnit's parallel execution on, so every test runs one at a time and the isolation rules go unchecked; platform/event/EventRetryTest already moves the clock without @Isolated. Turning parallel runs on makes the doc true, shortens CI before Catalogue adds its tests, and surfaces any test that leans on running alone. Found in the fresh review of LUME-51 (lume-api PR #33).

Built from: lume-api src/test/resources/junit-platform.properties, src/test/kotlin/com/lumeserve/api/platform/event/EventRetryTest.kt; docs/patterns/testing.md

Integration branch: chore/parallel-tests
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 lume-api's tests run in parallel, and the whole suite passes three runs in a row
- [x] #2 Every test that moves TestClock runs alone
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Agreed in chat:
- Classes and methods run concurrently: `junit.jupiter.execution.parallel.enabled=true`, with `mode.default` and `mode.classes.default` set to `concurrent`, and the default dynamic parallelism (one thread per core). The settings are in `src/test/resources/junit-platform.properties`.
- `@Isolated` (it runs alone) goes on every test that touches state the JVM shares:
  - every test that moves `TestClock`;
  - every test that reads captured output: Spring's `OutputCaptureExtension` swaps the JVM's single `System.out`;
  - every test that reads Sentry's events: Sentry's hub is global, and a context starting beside it sets it up again;
  - every test that attaches a Logback `ListAppender`.
- A Konsist rule over the test sources, next to the structural rules: a test class that does any of the four above is `@Isolated`, on itself or on a class it's nested in. It reads each class's own text, so a helper elsewhere that moves the clock is left to review (testing.md says so).
- The container allows 500 Postgres connections (`max_connections` in `TestDatabase`, with Testcontainers' `fsync=off` kept). Up to 32 cached contexts keep 2 pools each that can grow to 10, and they now start at once, which overran the old 100.
- A test that counts everything of a kind runs alone: the accounts' total and the stuck events' gauge (`EventMetricsTest`). testing.md's "never asserts a total across accounts" becomes that rule. The health-check tracing test looks only at spans for `/health`.
- `afterMigrate.sql` first takes a Postgres advisory lock (`pg_advisory_xact_lock`). Two contexts (or two instances) running it at once otherwise failed with "tuple concurrently updated".
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- First parallel run: 24 failures. 22 were Postgres refusing connections; the other two were the accounts total and the health-check spans.
- A later run failed in `afterMigrate.sql`, which runs on every Flyway run even when nothing migrates. Flyway's own lock doesn't cover it. This changes production too: two instances starting together could have hit it.
- `SentryTest` failed in 2 of 5 runs, until it was `@Isolated`.
- The suite takes about 98s locally (14 cores) against about 5 min in CI before.
- Fresh review: `EventMetricsTest` added to the isolated tests, `fsync=off` restored, the rule widened (whole class text, `?.` and `::` calls, method parameters, `ListAppender`), and conventions.md given the rule's row. After it: `./gradlew check` and two more full runs, all green.
- The `breaking-change` label is for LUME-111's change (PR #52), which merged into main without a release. This PR doesn't change the contract.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/53
<!-- SECTION:FINAL_SUMMARY:END -->
