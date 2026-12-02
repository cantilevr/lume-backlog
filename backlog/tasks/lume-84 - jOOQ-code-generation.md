---
id: LUME-84
title: jOOQ code generation
status: Done
assignee: []
created_date: '2026-12-02T11:05:03Z'
updated_date: '2026-12-02T12:00:00Z'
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
- [x] #1 One Gradle command regenerates the jOOQ classes of every schema that has migrations: `platform`'s into `platform.persistence.jooq`, each module's into its `internal.adapter.persistence.jooq`, and the fixture module's into `platform`'s test sources
- [x] #2 `./gradlew check` fails when the committed generated classes differ from what the current migrations generate
- [x] #3 Every statement the API and its tests make against lume's own tables goes through the generated classes; plain SQL is left only for transaction settings, advisory locks and catalog queries
- [x] #4 Every existing test still passes unchanged in what it checks
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `jooq-codegen` and `jooq-meta` as test dependencies, at the version Spring Boot's BOM gives (3.21).
- `JooqClassesTest`, built like `OpenApiTest`: it starts `TestPostgres`, migrates `platform`, every module `Schema.ofModules()` finds, then `test_module`, through `Migrations`, and runs jOOQ's `GenerationTool` with `KotlinGenerator` once per schema into a temporary directory. It compares that with the committed classes file by file, missing and extra files included. `./gradlew test -PwriteJooq` writes over the committed ones instead, as `-PwriteOpenApi` does for `openapi.json`.
- Targets: `platform` into `src/main/kotlin/.../platform/persistence/jooq`, each module into its `internal/adapter/persistence/jooq`, `test_module` into `src/test/kotlin/.../platform/testing/fixtures/module/jooq`.
- Tables, keys, indexes and records only: no routines, sequences, POJOs or DAOs, and not `flyway_schema_history`. `timestamptz` as `Instant`; a record's `NOT NULL` column non-null. No generated annotation or date, so the output is stable.
- The `jooq` packages are left out of ktlint (Spotless) and detekt.
- Move the plain SQL onto the generated classes: `JooqCommandLog`, `EventDeliveries`, and in the tests `CommandRows`, `EventRows`, `Widgets`, `NestedWidgets`, `Recorder`, `TestEvents`, `HistoryTriggerTest`, `RowLevelSecurityTest`, `JobLockTest`. Plain SQL stays for `set_config` and `current_setting`, the advisory locks, `show time zone` and `TenancyRulesTest`'s catalog queries.
- Konsist's jOOQ rule also keeps `platform.persistence.jooq` to `platform`.
- Docs: `patterns/modules.md`, `patterns/testing.md`, `modules/platform/persistence/persistence.md`, `modules/platform/testing/testing.md`, `conventions.md`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- jOOQ writes below its target directory by package, so each schema is generated into its own root in the temporary directory, and the package's subtree is what's compared and copied.
- The test task takes the committed `**/jooq/**` sources as inputs. Without that, an edit that doesn't change the compiled classes (a comment) left `:test` up to date, and the stale check never ran. Checked both ways: an edited generated file fails the test, and restoring it passes.
- Konsist needed no exclusion: the generated classes break none of its rules, so they stay in its scope.
- `kotlinNotNullRecordAttributes` is on, so a record's `NOT NULL` column reads as `T`, not `T?`. The table fields stay `T?`, as jOOQ makes them.
- Instants are still truncated to microseconds before they're written, as before: Postgres would round them otherwise.
- The database's own time stays the database's: `now()` became `currentInstant()`, and `interval '1 minute'` a `DayToSecond`.
- `CommandRows.rewriteChanges` now takes a jOOQ statement instead of a string.
- `TestModuleMigration.schema` is public, for the test.
- Konsist's "no module uses another's jOOQ classes" only matched `<module>.internal.adapter.persistence.jooq`, so a module could import `platform.persistence.jooq`. Agreed with the user in review: the rule now covers `platform`'s classes too, renamed "no module uses another's jOOQ classes, or platform's". Checked with a file in `identity` importing `platform`'s `COMMAND`: the rule failed, and passed once it was removed.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/19
<!-- SECTION:FINAL_SUMMARY:END -->
