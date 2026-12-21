---
id: DRAFT-16
title: 'lume-api: cheap tests run apart from the slow ones'
status: Draft
assignee: []
created_date: '2026-12-21T03:18:58Z'
updated_date: '2026-12-21T03:18:58Z'
labels: []
dependencies: []
type: chore
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
lume-api's tests are one suite, `test`, so running any of them means running all of them: CI's `check` job takes about 6½ minutes. A pre-commit hook (DRAFT-12) should run the cheap tests on every commit and leave the slow ones to CI, which needs the two told apart.

`docs/patterns/testing.md` names six kinds. Domain tests (plain objects, no Spring) and architecture tests (Konsist, Spring Modulith's check over the compiled code) start nothing. Use case, web, adapter and database tests start a Spring context, and with it Postgres from Testcontainers, or WireMock, S3Mock or Mailpit.

Open questions:
- How are they told apart: a separate Gradle test suite (its own source set, such as `unitTest` beside `test`), a JUnit tag on one side, or a convention such as the package or a base class?
- Which side is marked: the cheap tests, or the slow ones? Whichever is not marked must not slip to the wrong side unnoticed: should a Konsist rule fail a cheap test that starts a Spring context or a container?
- Are architecture tests cheap? Konsist reads every source file; time them.
- Does CI run the two as separate steps or jobs, so the cheap ones fail first?
- What does `./gradlew check` run: both, as now?

Not part of Cellar: Agents: to be planned into a milestone, or given an integration branch as a chore (doc-6, Tasks with no milestone).

Docs to update: lume-api `docs/patterns/testing.md` (Kinds of tests: which kinds are cheap and how each side runs), and `docs/conventions.md` where it lists the checks.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 One Gradle task runs only the domain and architecture tests, without starting a Spring context or a container
- [ ] #2 Another runs only the tests that start a Spring context or a container
- [ ] #3 Between them they run every test, once: none is left out and none runs in both
- [ ] #4 A cheap test that starts a Spring context or a container fails the build
- [ ] #5 CI runs both, and a failure in either fails the check
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
