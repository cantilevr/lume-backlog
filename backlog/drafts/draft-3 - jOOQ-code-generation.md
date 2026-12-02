---
id: DRAFT-3
title: jOOQ code generation
status: Draft
assignee: []
created_date: '2026-12-02T11:05:03Z'
updated_date: '2026-12-02T11:05:22Z'
labels: []
milestone: m-0
dependencies: []
type: chore
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The docs (`patterns/modules.md`, `patterns/tenancy.md`, `modules/account/persistence.md`) say jOOQ generates each module's classes from its schema into `<module>.internal.adapter.persistence.jooq`, and LUME-17's Konsist rule guards that package, but nothing generates them. LUME-24 left generation for the first table, LUME-27; LUME-27 and every task since wrote plain SQL through `DSLContext`, so it never came. LUME-40, `identity`'s first tables, is the first task that can't do without it.

Agreed with the user: the generated classes are committed, so compiling needs no Docker and the IDE sees them, and a test fails when they're stale, as for `openapi.json`. Generation runs against real Postgres (Testcontainers), with `platform`'s migrations first, since the modules' policies call its functions; the locations come from the `Module` enum, as `tenancy.md` says. No module has tables yet, so the fixture module in `platform`'s test sources (`test_module`) is generated the same way, which checks the mechanism before LUME-40 relies on it.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 One Gradle command regenerates the jOOQ classes of every module that has migrations, into that module's `internal.adapter.persistence.jooq` package, from its schema migrated after `platform`'s
- [ ] #2 `./gradlew check` fails when the committed generated classes differ from what the current migrations generate
- [ ] #3 The fixture module's `test_module` schema is generated the same way into `platform`'s test sources, and its committed classes pass the same check
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
