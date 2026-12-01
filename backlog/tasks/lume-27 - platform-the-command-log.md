---
id: LUME-27
title: 'platform: the command log'
status: In Review
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-01T01:15:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-26
type: feature
project: lume-api
ordinal: 27000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-api docs/modules/platform/command/command-log.md, patterns/commands.md, platform/jobs/jobs.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The same command id sent twice is carried out once, and the second answer is the first's
- [ ] #2 A transaction claims its command and writes it to the log as command-log.md says; a @Transactional method with no single @InAccount parameter, or two LockSpace entries with one number, fail a test
- [ ] #3 The hourly "Clear results" job clears results over 24 hours old and stale claims over an hour old
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `modules/platform/command/command-log.md`, `modules/platform/command/dispatcher.md`, `patterns/commands.md`, `modules/platform/jobs/jobs.md`, `modules/platform/persistence/persistence.md`, `patterns/tenancy.md`, `patterns/retention.md`, `modules/platform/security/actors.md` and `modules/platform/testing/testing.md`.

Agreed before starting, each a departure from the docs as written, updated in this pull request:
- **The claim is split out of the log.** `platform.command_claim` holds idempotency (the hash, state, claimed time and result); it belongs to no account and has no policy. `platform.command` is the log only, account-owned and permanent. A claim is reached only by the dispatcher, by its id and account.
- **"Clear results" is one system-wide sweep, not a command.** It runs hourly, holding its lock inside `Jobs`. It deletes from `command_claim` the done or written claims over 24 hours old and the running claims over an hour old. It isn't claimed or logged.
- **The dispatcher makes the id for System.** A command that names its account and has no id bound gets a UUIDv7 made by the dispatcher when the actor is `SystemActor` (a job's command). Any other actor gets a 400, `request.idempotency_key.missing`. A command that doesn't name its account always runs under a fresh id, ignoring the key, as commands.md says.
- **`LockSpace` starts with `INVITE_EMAIL(1)` and `SIGN_IN_EMAIL(2)`**, as command-log.md draws it.

**Tables** (platform migration `V3__create_command.sql`):
- `platform.command`: `id` PK, `account_id`, `name`, `actor_kind`, `person_id`, `occurred_at`, `received_at`, `caused_by`. It gets `in_account` from `afterMigrate.sql`, and its index starts with `account_id`. `command_change` and the trigger are LUME-28's.
- `platform.command_claim`: `id` PK, `account_id`, `request_hash`, `state` (`running`, `written`, `done`), `claimed_at`, `result` jsonb. It has an index on `(state, claimed_at)` for the sweep. `TenancyRulesTest` gets an explicit list of tables that carry `account_id` without a policy, on purpose, holding only this one.

**`CommandLog`, with its jOOQ adapter `JooqCommandLog`**, in `platform.command`:
- `claim(account, id, hash): Claim`: inserts a running claim in its own transaction, in the command's account, unless that account's log already holds the id. If it doesn't insert, it reads the claim; with no claim (cleared, but logged) it answers `Written`. Another account or another hash refuses with 422 `command.id_reused`. Otherwise it answers `Running`, `Written` or `Done(result)`. A running claim over a minute old is taken over in one `update ... where state = 'running' and claimed_at < now() - interval '1 minute'`, and answers `New` only if it changed the row.
- `log(entry)`: inserts the log row, and for a claimed command flips its claim to written, in the writing transaction. This replaces `markWritten` and `logUnclaimed`: the log only ever holds commands that wrote.
- `finish(id, result)` stores the result as JSON, marked done. `release(id)` deletes a claim still running.
- `clearResults()`: the sweep. It deletes whole claims, results included.

**The dispatcher**, for a command:
1. Checks as today.
2. Works out the id: the bound one, one it makes for System, or a fresh one for a command that doesn't name its account.
3. If it names its account, hashes the command and claims it:
   - the hash is SHA-256 over the use case's permission name and the command as JSON with alphabetical keys;
   - `Done` answers the stored result, read back as the use case's result type;
   - `Running` answers 409 `command.in_progress`, `Retry-After: 1`;
   - `Written` answers 409 `command.already_done`.
4. Binds a `RunningCommand` (id, name, account, claimed or not) around `execute`.
5. Finishes or releases.

**`LumeTransactionManager`**: as a writing transaction opens in an account, inside a `RunningCommand`, it sets `app.command_id` and calls `log`, with the actor (`causedBy` if set, else `actor`), the person, `occurredAt` and the clock's now as `received_at`. A read-only transaction is neither marked nor logged.

**Locks**: `LockSpace` (an enum with `number`), and `TransactionLocks.lock(space, key)`. Its adapter `JooqTransactionLocks` is the only caller of `pg_advisory_xact_lock(space.number, hashtext(key))`.

**Jobs**: `ClearResults`, in `platform.command`'s job adapter, with `@Scheduled(cron = "0 0 * * * *")` and `@SchedulerLock(name = "clear-results")`. It calls `CommandLog.clearResults()`.

**Tests** (against the test module):
- Idempotency: the same id sent twice runs once, and the second answer equals the first. The use case counts its runs and returns a fresh value.
- Each claim answer: Running gives 409 with `Retry-After`, Written gives 409, Done gives the stored result.
- The same id from another account, or with a different command, gives 422.
- A failed use case releases its claim, so a retry runs.
- A running claim over a minute old is taken over by one retry only, with two racing.
- A request-actor command with no id gives 400.
- A System command with no id gets one made.
- A command that doesn't name its account runs again on retry.
- The writing transaction writes the log row with its actor, `occurredAt`, and `app.command_id` set, and marks the claim written. A rolled-back transaction leaves the claim running and no log row.
- Architecture: every `@Transactional` method in main code has exactly one `@InAccount` parameter unless it's `@OutsideAccount`; no two `LockSpace` entries share a number.
- `TransactionLocks`: a second transaction waits for the first's lock.
- `ClearResults`: clears done results over 24 hours old and running claims over an hour old, and leaves younger ones. It checks only its own rows.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Settled in discussion before starting: the four decisions at the top of the plan. A system-wide sweep would hit row-level security on `command`. Since the claim is machinery with a TTL, and the log is the account's history, the claim moved out. Its result stays reachable only by its unguessable id, with the account and the hash checked as well.
- Agreed while building: no `Refusal` answered 400, so a new kind, `Malformed`, answers `request.idempotency_key.missing` (errors.md gains it). The sweep deletes whole claims, not just their results, so `command_claim` stays small. A replay over a day old then runs again, unless the command wrote: then the log holds its id.
- From that: `claim` runs in the command's account and won't claim an id already in the log, answering `Written` (409 `command.already_done`). Without this, a late retry of a command that wrote would run again and fail on its own log row.
- `markWritten` and `logUnclaimed` became one `log`, called by `LumeTransactionManager` in the writing transaction for claimed and unclaimed commands alike, so the log holds only commands that wrote. It writes through the transaction's own connection: the connection isn't bound to the thread yet while the transaction opens. `LumeTransactionManager` gets `CommandLog` through an `ObjectProvider`, since jOOQ's beans need the transaction manager first.
- Only a transaction that is in an account, isn't read-only, and runs inside a `RunningCommand` is logged and marked. A second writing transaction in one command fails on its log row, which keeps the "one writing transaction" rule loud.
- Claim times use the database's clock (`now()`), as the takeover statement in command-log.md does, so tests age a claim by moving `claimed_at` back, not by moving `TestClock`.
- A `Unit` result is stored as JSON `null`, and read back as `Unit`.
- `UseCaseTest.send` now sends a fresh command id by default, as a client does, so existing tests of account commands keep running. Pass `commandId` to retry, or `null` to send without a key.
- `afterMigrate.sql` skips `platform.command_claim` by name, and `TenancyRulesTest` checks that it has no policy at all and is the only table on that list.
- The structural rule also refuses a class marked `@Transactional` as a whole, since `InAccountAspect` only sees method annotations. I checked it catches a violation by removing `@OutsideAccount` from a method, then restored it.
- `caused_by` stays empty: events, which bring the causing command, are LUME-39. `command_change` and its trigger are LUME-28.
- The tests ran locally against Postgres (Docker), and `./gradlew check` is green.
<!-- SECTION:NOTES:END -->
