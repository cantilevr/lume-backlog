---
id: DRAFT-5
title: Run lume-api's tests in parallel, as testing.md says
status: Draft
assignee: []
created_date: '2026-12-03T14:00:22Z'
labels: []
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
lume-api's `docs/patterns/testing.md` says tests run in parallel, kept apart by fresh ids and row-level security, and that a test moving `TestClock` is marked `@Isolated` so it runs alone. But `src/test/resources/junit-platform.properties` holds only `spring.test.constructor.autowire.mode=all`: JUnit's parallel execution is never turned on, so every test runs one at a time and the isolation rules go unchecked.

`platform/event/EventRetryTest` already moves the clock (`clock.advance`) without `@Isolated`, and would break other tests once they run alongside it.

Turning parallel runs on (`junit.jupiter.execution.parallel.enabled` and its modes) would make the doc true and shorten CI. It would also surface any test that leans on running alone: `EventRetryTest` first. Or the doc changes to say tests run one at a time. Found in the fresh review of LUME-51 (lume-api PR #33).
<!-- SECTION:DESCRIPTION:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
