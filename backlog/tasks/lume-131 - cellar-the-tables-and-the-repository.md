---
id: LUME-131
title: 'cellar: the tables and the repository'
status: Done
assignee: []
created_date: '2026-12-08T15:25:23Z'
updated_date: '2026-12-09T23:52:00Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-130
type: feature
project: lume-api
ordinal: 106000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from cellar `persistence.md` and `application.md` (`WineStore`, `WineReader`). Builds: - `cellar.wine`, with its policy, history, check constraints and list index, and `cellar.wine_grape`, with its constraints, the index `wine_grape_grape_key` included; - the collation `cellar.pt_primary`; - `WineRepository` (`insert`, `find`), `JooqWineRepository`, `WineRecord` and `WineReader`'s `get`.

The tables move here from the module's task, so each is reviewable in one sitting. `sheet_key` is in `cellar.wine` from here, empty until LUME-155.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A wine is stored with its facts, its grapes in order and its listing's id, and read back in its account alone.
- [x] #2 A wine saved with two grapes differing only in case or accents is refused with `cellar.grapes.duplicate`, even when the domain's check is bypassed.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `cellar`'s first migration, `V1__create_wine.sql`, in `internal/adapter/persistence/migration/`:
  - the collation `cellar.pt_primary` (`pt-u-ks-level1`, nondeterministic), as `account.pt_primary`;
  - `cellar.wine`: `(account_id, id)` its key, `id` the listing's, no foreign key; producer, region, vintage, alcohol, `sheet_key` (empty until LUME-155), status, `created_at`, `version`. Checks: alcohol 0 to 250, vintage from 1800, status `DRAFT` or `PUBLISHED`. The list's index on `(account_id, producer collate cellar.pt_primary nulls last, region collate cellar.pt_primary nulls last, vintage nulls last, id)`;
  - `cellar.wine_grape`: `(account_id, id)`, `id` defaulting to `uuidv7()`; `(account_id, wine_id)` references the wine `on delete cascade`; `(account_id, wine_id, position)` unique, position from 0; grape 1 to 120 characters, as the diagram says; `wine_grape_grape_key`, a unique index on `(account_id, wine_id, grape collate cellar.pt_primary)`.
  - `afterMigrate.sql` gives both the standard policy and the history trigger.
- jOOQ classes generated into `cellar.internal.adapter.persistence.jooq` (`-PwriteJooq`).
- `WineRepository` (`find(account, id)`, `insert(wine)`) in `application/port/`, and `JooqWineRepository`: `insert` writes the wine, then its grapes with `position` their index; `find` reads the wine and its grapes in `position` order, filtered by the account as well as by the policies (agreed, as `listing` does). A `DuplicateKeyException` on `wine_grape_grape_key` becomes `Refused(cellar.grapes.duplicate)`, with the exception as its cause (agreed: a refusal with no field, since the repository knows nothing of the request); any other is rethrown.
- `WineRecord(wine, listing: ListingDetails)` and `WineReader.get(account, id)`: one read-only transaction, the wine or `NotFound(cellar.wine.not_found)`, then `ListingApi.get`.
- Fixtures: `CellarFixtures` with `WineBuilder.aWine(account, facts, name, notes, offers, status)`, creating its listing through `ListingApi` in the same fixture command, then the wine (`sheet` comes with LUME-155), and `WineRows` for the policies' tests.
- Tests: `WineRepositoryTest` (facts, grapes in order, the listing's id, another account's wine not found; two grapes the domain lets through but the collation holds equal, such as "Weißburgunder" and "Weissburgunder", refused with `cellar.grapes.duplicate`), `WineTablesTest` (policies, history, checks, the grape index refusing case and accent variants written past the domain), `WineReaderTest` (`get`, and not found).
- Docs: cellar `persistence.md` (`find(account, id)`, what exists, the refusal), `application.md`'s diagram, `testing.md`, `add-wine.md` and `change-wine.md`'s refusals (`cellar.grapes.duplicate` with no field, when only the database catches it).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: the repository refuses with `Refused(cellar.grapes.duplicate)`, no field; `find` takes the account, as `listing`'s does.
- Agreed after the first review: the Postgres driver becomes a compile dependency, and `platform`'s `DuplicateKeyException.violates(constraint)` reads the constraint's name from `PSQLException`. Only `platform` imports the driver, a new Konsist rule (checked by hand: a planted import in `cellar` fails it). `conventions.md` and `platform/persistence.md` say so.
- Agreed after the first review: `Vintage.stored(year)` rebuilds a stored vintage without checking it against today, so `JooqWineRepository` no longer needs the clock. Giving every value type a `stored` factory, with Konsist rules for its use, is a separate task (a draft in `lume-backlog`).
- No code translated a unique constraint into a refusal before this; `platform/persistence.md` describes the pattern, and this is its first use.
- The domain's `Grapes` check (`String.folded()`) and the collation don't agree on everything: "Weißburgunder" and "Weissburgunder" pass the domain, and `cellar.pt_primary` holds them equal. Only the index catches those, so `add-wine.md` and `change-wine.md` list `cellar.grapes.duplicate` with no field for them.
- `WineBuilder.grapesUnchecked()` builds `Grapes` past the domain's check, through the value class's `box-impl`, for the AC's "even when the domain's check is bypassed". Test code only.
- The diagrams now show `find(account, id)` next to `findAll(ids)` and `lock(id)`. Those come with their own tasks, which should take the account too, as listing's do.
- A fresh-context review found no bugs. Fixed from it: a test that grapes come back by `position` whatever order they were written in, the fixtures' texts held to 80 characters as listing's are, and a nested test class renamed so it no longer shares its name with `Grapes`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/69
<!-- SECTION:FINAL_SUMMARY:END -->
