---
id: LUME-28
title: 'platform: the history trigger'
status: In Review
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-01T20:22:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-27
type: feature
project: lume-api
ordinal: 28000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-api docs/patterns/commands.md, modules/platform/persistence/persistence.md, patterns/tenancy.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every change to a customer table is recorded in `command_change` by the history trigger, with its command
- [ ] #2 A write to a customer table outside a command fails
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
The design was agreed before any code. The docs change is this pull request's first commit.

- **Attaching:** `platform`'s shared `afterMigrate.sql` attaches the history trigger to every table with `account_id`, in every schema, except `platform.command` and `platform.command_change`. It does this in the same loop as the `in_account` policy, and only where the trigger is missing.
- **The function** (`platform`'s migration): `after insert or update or delete ... for each row`.
  - When `current_user` isn't `lume_app`, it lets the write through unlogged. Migrations run as `lume_owner`.
  - When `app.command_id` isn't set, it raises: a write outside a command fails.
  - Otherwise it inserts a change row. `before` is null on an insert and `after` is null on a delete. Every touched row is recorded.
- **`platform.command_change`** (`V4`):
  - `id` defaults to `uuidv7()`.
  - `account_id` is the row's own.
  - `command_id` is the command that made the change.
  - `table_name` is schema-qualified, like `identity.person`.
  - `row_id` is `not null`, taken from the row's `id`.
  - `before` and `after` are `jsonb`.
  - The foreign key is `(account_id, command_id)` → `command(account_id, id)` with `on delete cascade`, which needs a unique `(account_id, id)` on `command`.
  - It has an index on `(account_id, command_id)`.
- **Fixture:** `Widgets`' writing methods first call `CommandLog.written` with a fresh command that wasn't claimed, so they write inside a command.
- **Tests:**
  - A command inserts, updates and deletes a widget, and each change row is checked.
  - A `lume_app` write without a command is refused.
  - A `lume_owner` write passes without being logged.

Consciously skipped as low-impact edges:
- `TRUNCATE`: `lume_app` isn't granted it.
- An account purge writing many change rows: that is for the retention task.
- Large `before`/`after` JSON.
- A structural test that every customer table has a single `id` primary key: suggested as a draft.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Unlogged migrations:** the trigger checks `current_user <> 'lume_app'`. Flyway connects as `lume_owner`, so its writes pass unlogged. Disabling triggers with `session_replication_role` needs a superuser, which the managed database doesn't give.
- **Reading the row:** `record_change` reads `account_id` and `id` from the row as JSON (`to_jsonb(new)`, or `old` on a delete), so the same function serves every table. A table without a uuid `id` fails on its first write, by the `not null` on `row_id`.
- **The policy:** `command_change` has `account_id`, so `afterMigrate.sql` gives it the `in_account` policy like any customer table. The trigger's insert is held to the transaction's account by it.
- **`FixtureCommand` (test sources):** logs a fresh command that wasn't claimed, but only when no `RunningCommand` is bound. Inside a command, `CommandWrites` has already set `app.command_id`, and a second `written` would fail.
  - `Widgets`' writing methods call it.
  - So does `Recorder.writeAround`, which a `CommandLogTest` test uses to open a transaction outside any command.
- **Rejected alternative:** setting `app.command_id` to a random id in the fixtures. The foreign key to `command` needs a real row.
- **The claim:** it is now `insert ... on conflict do nothing`, with no conflict target, as agreed after CI failed. The new unique `(account_id, id)` let two claims racing in one account meet on that constraint instead of the primary key, which raised a `DuplicateKeyException` (`CommandLogTest` › two first sends racing on one id can't both claim it).
- **Suggested as a draft for the backlog, not built here:** a structural test that every customer table has a single uuid `id` primary key. The fixture's `widget` table has `(account_id, id)`; it still names its row by `id`.
<!-- SECTION:NOTES:END -->
