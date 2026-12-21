---
id: LUME-317
title: 'platform: erasing change history'
status: In Progress
assignee: []
created_date: '2026-12-18T23:01:30Z'
updated_date: '2026-12-21T11:24:00Z'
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
- [ ] #1 `ChangeHistory.erase` deletes the current account's change rows of the named table's deleted rows, and answers how many; `lume_app` still can't delete change rows itself
- [ ] #2 It deletes nothing, raising, outside an account, without a running command, for a table the history trigger isn't on (or `platform.command` or `platform.command_change`), or when any of the ids is still a live row of the table
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `modules/platform/persistence/persistence.md` (Erasing history), `patterns/retention.md` and `modules/platform/testing/testing.md` (`ChangeHistoryTest`), which already describe it:

- **Migration** `V8__create_erase_changes.sql` in `platform`'s migrations, after LUME-291's V7:
  - `platform.erase_changes(table_name text, row_ids uuid[]) returns integer`, plpgsql, `security definer`, `set search_path = pg_catalog, platform`, owned by `lume_owner` (the migration's role). In order, raising and deleting nothing on any failure:
    1. `platform.current_account()`, which raises outside an account;
    2. `app.command_id` set;
    3. `parse_ident(table_name)` gives schema and table; the table must carry the `record_change` trigger calling `platform.record_change()`, read from `pg_trigger`, and is never `platform.command` or `platform.command_change`;
    4. no row of that table has an `id` in `row_ids` (`format('%I.%I')`, executed dynamically).
  - Then deletes `command_change` rows of the current account with that `table_name` (as the trigger writes it, `schema.table`) and `row_id = any(row_ids)`, and answers the count.
  - An index `command_change_account_row` on `(account_id, table_name, row_id)` for that delete.
  - `afterMigrate.sql` already grants `lume_app` `EXECUTE` on every function, and still revokes `UPDATE`/`DELETE` on `command_change`.
- **Kotlin**, in `platform.persistence`:
  - `ChangeHistory` interface: `erase(@InAccount account: AccountId, table: String, ids: Collection<UUID>): Int`.
  - `JooqChangeHistory`: `@Transactional(propagation = MANDATORY)`, `select platform.erase_changes(?, ?::uuid[])` through jOOQ's plain SQL.
  - jOOQ classes regenerated for the new index.
- **Tests**: `ChangeHistoryTest` against the test database, with `Widgets`: erase after a delete removes that row's change rows (old ones and the deleting command's), answers how many, leaves other rows' and other accounts' alone; refusals, each deleting nothing: outside an account, outside a command, a table without the trigger, `platform.command`, `platform.command_change`, an unqualified name, an id still live; and `erase` outside a transaction. `HistoryTriggerTest` already shows `lume_app` can't delete change rows itself.
- **Docs**: persistence.md gains the index and the live-row check's scope.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: `command_change` gains an index on `(account_id, table_name, row_id)` for erase's delete; persistence.md names it.
- Agreed with the user: the live-row check refuses an id that is a row of the table in any account, not only the current one. The function runs as the owner, so row-level security doesn't apply, and some trigger tables (`account.account`) have no `account_id`; refusing across accounts is stricter and the same for every table. persistence.md says so.
<!-- SECTION:NOTES:END -->
