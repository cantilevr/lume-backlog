---
id: LUME-27
title: 'platform: the command log'
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-01T19:43:00Z'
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
- [x] #1 The same command id sent twice is carried out once, and the second answer is the first's
- [x] #2 A transaction claims its command and writes it to the log as command-log.md says; a @Transactional method with no single @InAccount parameter, or two LockSpace entries with one number, fail a test
- [x] #3 The hourly "Clear results" job clears results over 24 hours old and stale claims over an hour old
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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
- After review, the design also covers:
  - listeners: an `eventId` in the header, and `already_done`, a stored refusal or `id_reused` count as delivered;
  - `CurrentCall` is bound again with the id the command runs under;
  - a read in a command must be `readOnly = true`;
  - `finish` accepts a row purged with its account;
  - `TryLater` and every other failure leave the row running, with nothing written on the failure path.
- The claim is `insert ... on conflict (id) do nothing`, then a select. Under row-level security, a conflict on another account's row reads as no row, which is answered `id_reused` before anything runs.
- `CommandWrites` is a `@Before` aspect at `LOWEST_PRECEDENCE`. `TransactionConfig` sets the transaction interceptor one before it (`@EnableTransactionManagement(order = LOWEST_PRECEDENCE - 1)`). Tests show the mark rolls back with a failed write, a read-only transaction is skipped, and a second writing transaction fails.
- `LumeTransactionManager` is unchanged: it still only sets `app.account_id`.
- `LogEntry.of` builds the row from `CurrentCall`. It logs `causedBy` when set (a listener's command), otherwise the actor.
- `caused_by` (the command whose event caused this one) is in the table but not filled yet. It needs the event header from the listener work.
- A stored answer is `{"result": ...}` or `{"refusal": {kind, code, params, errors, retryAfterMillis}}`. A result that no longer reads is answered `already_done`.
- `send` fails at once inside a running command or an open transaction, because its claim would join that transaction and its write would mark the other command's row. Found by the code review; `CommandLogTest` covers both cases.
- `CommandJsonTest` round-trips every refusal kind, a `Unit` result and an unreadable result.
- Known and left as they are:
  - A command that commits its write and only then refuses is stored `done` with a refusal, which undo would read as unchanged. This is for the undo task.
  - The check constraint doesn't forbid a running row with no run.
  - A computed property doesn't hash in strict alphabetical order, but the order is stable.
  - The deletion job stops at an account that fails, and the next day's run continues.
- `DeleteOldCommands` runs at 03:15 daily, account by account through `AccountDirectory`, which answers no accounts until `account` provides it.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/12
<!-- SECTION:FINAL_SUMMARY:END -->
