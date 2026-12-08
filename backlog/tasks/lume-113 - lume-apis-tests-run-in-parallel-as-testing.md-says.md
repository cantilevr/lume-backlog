---
id: LUME-113
title: lume-api's tests run in parallel, as testing.md says
status: In Progress
assignee: []
created_date: '2026-12-03T14:00:22Z'
updated_date: '2026-12-08T18:28:00Z'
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
- [ ] #1 lume-api's tests run in parallel, and the whole suite passes three runs in a row
- [ ] #2 Every test that moves TestClock runs alone
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Agreed in chat:
- Classes and methods run concurrently: `junit.jupiter.execution.parallel.enabled=true`, with `mode.default` and `mode.classes.default` both `concurrent` and the default dynamic parallelism (one thread per core), in `src/test/resources/junit-platform.properties`.
- `@Isolated` (it runs alone) goes on every test that moves `TestClock` and on every test that reads captured output. Spring's `OutputCaptureExtension` swaps the JVM's single `System.out`, and `JobLogTest` counts every line its job logs. That means `EventRetryTest` (it moves the clock), plus `RequestBoundaryTest`, `JobLogTest`, `EventsTest` and `EventRetryTest` (they read captured output).
- A Konsist rule over the test sources, next to the structural rules: a test class that moves `TestClock` (`advance`/`set`) or reads captured output (`CapturedOutput` parameter, or `@ExtendWith(OutputCaptureExtension::class)`) is `@Isolated`, itself or through a class it's nested in.
- `docs/patterns/testing.md`: the captured-output rule next to the clock rule, and the Konsist rule in its architecture row.
- Settled without asking: Hikari's pool stays at its default. Flyway takes a Postgres advisory lock, so contexts starting together don't migrate at the same time. Jobs firing on their own schedule are LUME-115's.
- #1 is checked with three full runs locally and three in CI.
<!-- SECTION:PLAN:END -->
