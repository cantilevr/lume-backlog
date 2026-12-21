---
id: LUME-317
title: 'platform: erasing change history'
status: Done
assignee: []
created_date: '2026-12-18T23:01:30Z'
updated_date: '2026-12-21T12:13:00Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-291
type: feature
project: lume-api
ordinal: 262000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Agents, The connection lives on, and ends cleanly.

Built from `modules/platform/persistence/persistence.md` (Erasing history, `platform.erase_changes`),
`patterns/retention.md`. After LUME-291, whose migration it follows.

The class diagram it carries:

```mermaid
classDiagram
  class ChangeHistory {
    <<interface>>
    +erase(@InAccount account, table, ids) Int
  }
  class JooqChangeHistory
  class erase_changes {
    <<SECURITY DEFINER function>>
    +platform.erase_changes(table_name text, row_ids uuid[]) integer
  }
  JooqChangeHistory ..|> ChangeHistory
  JooqChangeHistory ..> erase_changes
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `ChangeHistory.erase` deletes the current account's change rows of the named table's deleted rows, and answers how many; `lume_app` still can't delete change rows itself
- [x] #2 It deletes nothing, raising, outside an account, without a running command, for a table the history trigger isn't on (or `platform.command` or `platform.command_change`), or when any of the ids is still a live row of the table
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `modules/platform/persistence/persistence.md` (Erasing history), `patterns/retention.md` and `modules/platform/testing/testing.md` (`ChangeHistoryTest`), which already describe it:

- **Migration** `V8__create_erase_changes.sql` in `platform`'s migrations, after LUME-291's V7:
  - `platform.erase_changes(table_name text, row_ids uuid[]) returns integer`, plpgsql, `security definer`, `set search_path = pg_catalog, platform, pg_temp`, catalog tables schema-qualified, owned by `lume_owner` (the migration's role). In order, raising and deleting nothing on any failure:
    1. `platform.current_account()`, which raises outside an account;
    2. `app.command_id` set;
    3. `parse_ident(table_name)` gives schema and table; the table must carry the `record_change` trigger calling `platform.record_change()`, read from `pg_trigger`, and be owned by `lume_owner` (`platform.command` and `platform.command_change` carry no trigger, so they fail here);
    4. no row of that table has an `id` in `row_ids` (`format('%I.%I')`, executed dynamically).
  - Then deletes `command_change` rows of the current account with that `table_name` (as the trigger writes it, `schema.table`) and `row_id = any(row_ids)`, and answers the count.
  - An index `command_change_account_row` on `(account_id, table_name, row_id)` for that delete.
  - `afterMigrate.sql` already grants `lume_app` `EXECUTE` on every function, and still revokes `UPDATE`/`DELETE` on `command_change`.
- **Kotlin**, in `platform.persistence`:
  - `ChangeHistory` interface: `erase(account: AccountId, table: String, ids: Collection<UUID>): Int`.
  - `JooqChangeHistory`: `@Transactional(propagation = MANDATORY)` with `@InAccount account`, `select platform.erase_changes(?, ?::uuid[])` through jOOQ's plain SQL.
  - jOOQ classes regenerated for the new index.
- **Tests**: `ChangeHistoryTest` against the test database, driven by a new `ErasingWidgets` fixture.
- **Docs**: persistence.md, tenancy.md and platform's testing.md.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: `command_change` gains an index on `(account_id, table_name, row_id)` for erase's delete; persistence.md names it.
- Agreed with the user: the live-row check refuses an id that is a row of the table in any account, not only the current one. The function runs as the owner, so row-level security doesn't apply, and some trigger tables (`account.account`) have no `account_id`; refusing across accounts is stricter and the same for every table. persistence.md says so.
- Agreed with the user: `platform.erase_changes` is the one exception to tenancy.md's "functions never use `SECURITY DEFINER`". tenancy.md says so and why the rule exists, and `TenancyRulesTest` now allows exactly that function.
- Found while weighing that exception: persistence.md fixed the `search_path` to `pg_catalog, platform`. Postgres searches the temporary schema first unless it's listed, and `lume_app` may create temporary tables, so a temporary `pg_trigger` could fake the catalog check. Agreed with the user: the path is `pg_catalog, platform, pg_temp`, every catalog table is schema-qualified, and a test shadows `pg_trigger`, `pg_class` and `pg_namespace` (it fails against the old function). persistence.md says so.
- Review, round 1 (fresh-context reviewer): `lume_app` could attach the `record_change` trigger to a temporary view or table it owns, whose read runs its own functions; `erase_changes` reading it as the owner would run them with the owner's rights. The reviewer reproduced it deleting every account's history. Fixed: only a table owned by `lume_owner` (the definer, `current_user`) passes the catalog check; persistence.md says so and why. Also from round 1: the explicit `platform.command`/`command_change` clause was dropped as redundant (the trigger check refuses both; their test cases stay), `JooqChangeHistory` reads the count with `fetchSingle(...).get(0, Int::class.java)`, and a doc line was rewrapped.
- Review, round 2: the attack test couldn't tell whether the smuggled code ran, since the rollback hid its delete. Now the smuggled function raises, the temporary table holds a row with the erased id and a policy calling it, and the test asserts the refusal; without the ownership check it fails with "smuggled code ran". A `relkind` check added in round 1 was dropped: removing it failed nothing, as ownership already refuses every `lume_app` relation and migrations attach the trigger only to tables. Every point settled.
- `ErasingWidgets`, a test-module fixture beside `Widgets`, drives `ChangeHistory.erase`; platform's testing.md describes it.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/135
<!-- SECTION:FINAL_SUMMARY:END -->
