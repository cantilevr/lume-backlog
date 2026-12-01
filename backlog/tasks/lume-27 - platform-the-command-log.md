---
id: LUME-27
title: 'platform: the command log'
status: In Review
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-01T17:49:00Z'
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
This replaces #11, whose design was scrapped. The design was agreed first, and is written into the docs as this pull request's first commit, for review before any code.

- **One table.** A command has one row in `platform.command`, under its account and the standard policy: no separate claim table and no tenancy exception. It is written in three steps, each committed on its own (`command/command-log.md`):
  1. The claim: `running`, with the request's hash and a run token, before the use case runs.
  2. The change: the writing transaction marks the row `written`.
  3. The answer: `finish` stores the result, or the refusal, as `done`.
- **Retries** are answered from the row:
  - running: 409 `in_progress`;
  - running for over a minute: taken over in one statement, under a new run;
  - written: 409 `already_done`;
  - done: the stored answer;
  - another hash, or a row the policy hides (another account): 422 `id_reused`.
- **Failures:**
  - A refusal is stored and replayed.
  - A crash leaves the row running, for a retry to take over.
  - Nothing is ever deleted while in use.
  - A stored result that no longer reads after a deploy answers `already_done`.
- **Marking written:** `CommandWrites` is an aspect just inside the transaction interceptor. On a new, writing transaction in an account, with a `RunningCommand` bound, it:
  - sets `app.command_id`;
  - marks the row `written`, matching on the run, or, for an unclaimed command, inserts it.
  The transaction manager only sets `app.account_id`. A second writing transaction in one command fails.
- **Ids:**
  - A command that names its account takes the `Idempotency-Key`.
  - A System actor's command gets a fresh UUIDv7.
  - Anyone else without a key gets 400 `request.idempotency_key.missing` (`Malformed`).
  - Unclaimed commands (the invite) run under a fresh id.
- **Retention:** rows are deleted whole after 90 days by Delete old commands, daily, account by account through `AccountDirectory`. 90 days is longer than the 7 days an offline command may wait.
- **Rules:**
  - Konsist: a `@Transactional` method has exactly one `@InAccount` parameter, unless `@OutsideAccount`; no class-level `@Transactional`; no `TransactionTemplate` outside `platform`.
  - A test: no two `LockSpace` entries share a number.
  - `TransactionLocks` takes `pg_advisory_xact_lock`.
- **Tests:** Testcontainers tests for each answer, two claims racing on one id, a takeover, a crash after `written`, a stored refusal, the aspect's order, and the deletion job.

Consciously skipped as low-impact edges:
- a retry more than 90 days later runs again;
- a takeover while the first run still hangs may repeat its outside work;
- a request hash that changes across a deploy gives `id_reused`;
- a result that fails to serialize leaves the row `written`.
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
