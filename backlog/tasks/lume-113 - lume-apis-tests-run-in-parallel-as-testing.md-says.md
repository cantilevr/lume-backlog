---
id: LUME-113
title: lume-api's tests run in parallel, as testing.md says
status: To Do
assignee: []
created_date: '2026-12-03T14:00:22Z'
updated_date: '2026-12-08T17:27:03Z'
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
