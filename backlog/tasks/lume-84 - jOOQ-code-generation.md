---
id: LUME-84
title: jOOQ code generation
status: To Do
assignee: []
created_date: '2026-12-02T11:05:03Z'
updated_date: '2026-12-02T11:16:35Z'
labels: []
milestone: m-0
dependencies:
  - LUME-39
type: chore
project: lume-api
ordinal: 39500
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The docs (`patterns/modules.md`, `patterns/tenancy.md`, `modules/account/persistence.md`) say jOOQ generates each module's classes from its schema into `<module>.internal.adapter.persistence.jooq`, and LUME-17's Konsist rule guards that package, but nothing generates them. LUME-24 left generation for the first table, LUME-27; LUME-27 and every task since wrote plain SQL through `DSLContext`, so it never came. LUME-40, `identity`'s first tables, is the first task that can't do without it.

Agreed with the user: the generated classes are committed, so compiling needs no Docker and the IDE sees them, and a test fails when they're stale, as for `openapi.json`. Generation runs against real Postgres (Testcontainers), with `platform`'s migrations first, since the modules' policies call its functions; the locations come from the `Module` enum, as `tenancy.md` says.

Also agreed: the plain SQL written so far moves onto the generated classes, so the code has one way of reaching lume's tables. That covers `platform`'s own tables (`command`, `command_change`, `event_publication`, `shedlock`), whose classes go in `platform.persistence.jooq` since `platform` has no `internal/adapter/`, and the fixture module's `test_module` tables in `platform`'s test sources, which also check the mechanism before any real module has tables. Plain SQL stays only where no table of ours is involved: transaction settings (`set_config`, `current_setting`), advisory locks, and `TenancyRulesTest`'s queries over Postgres's catalog.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 One Gradle command regenerates the jOOQ classes of every schema that has migrations: `platform`'s into `platform.persistence.jooq`, each module's into its `internal.adapter.persistence.jooq`, and the fixture module's into `platform`'s test sources
- [ ] #2 `./gradlew check` fails when the committed generated classes differ from what the current migrations generate
- [ ] #3 Every statement the API and its tests make against lume's own tables goes through the generated classes; plain SQL is left only for transaction settings, advisory locks and catalog queries
- [ ] #4 Every existing test still passes unchanged in what it checks
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
