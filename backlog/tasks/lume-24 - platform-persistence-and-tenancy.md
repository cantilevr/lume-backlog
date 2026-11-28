---
id: LUME-24
title: 'platform: persistence and tenancy'
status: In Progress
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-28T14:39:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-23
type: feature
project: lume-api
ordinal: 24000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-api docs/patterns/tenancy.md; modules/platform/persistence/persistence.md; platform/testing/testing.md; patterns/metrics.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Flyway migrates on start as `lume_owner`, and every request and job runs as `lume_app`
- [ ] #2 A row carrying one account's id can't be read or written from another account's call, through row-level security, proven by a test
- [ ] #3 Tests run against a real Postgres from Testcontainers, sharing one container, with the test base classes in platform/testing/testing.md
- [ ] #4 /health answers DOWN when the database can't be reached
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `patterns/tenancy.md`, `modules/platform/persistence/persistence.md`, `patterns/testing.md`, `modules/platform/testing/testing.md`, `patterns/metrics.md` and `modules/platform/command/command-log.md`.

**Dependencies.** Spring Boot's JDBC, jOOQ and Flyway starters, the Postgres driver (with `flyway-database-postgresql`), and Testcontainers' Postgres module for tests. No jOOQ code generation yet: `platform` has no table of its own in this task, so generation comes with the first one (LUME-27's `command`).

**Migrations, as `lume_owner`.**
- `PlatformMigrations` runs one Flyway per schema, each with its own history table: first `platform`, then every `Module` entry whose migrations exist, from `com/lumeserve/api/<module>/internal/adapter/persistence/migration/`. It takes `spring.flyway.user`/`password`, and Boot's single Flyway run is turned off.
- `platform`'s `V1` creates the `platform` schema and `platform.current_account()`. It raises one error outside any account and a different one when `app.account_id` was never set.
- Each schema's `afterMigrate.sql` does two things:
  - gives every table with `account_id` and no policy RLS (`ENABLE` and `FORCE`) and the standard policy, `account_id = platform.current_account()`;
  - grants `lume_app` `USAGE` on the schema, `SELECT/INSERT/UPDATE/DELETE` on its tables, `USAGE` on its sequences, and `EXECUTE` on its functions.

**Requests and jobs, as `lume_app`.** `spring.datasource.*` stays `lume_app`, so every request and job runs as it.

**The account per transaction.**
- `@InAccount` marks a `@Transactional` method's account parameter; `@OutsideAccount` marks a method that acts on no account.
- `InAccountAspect` runs before the transaction opens and hands the account (or "outside") to `LumeTransactionManager`.
- `LumeTransactionManager` (a `DataSourceTransactionManager`) sets `app.account_id` with `set_config(..., true)` in `prepareTransactionalConnection`, or marks the transaction outside.
- `app.command_id`, claims and the "exactly one `@InAccount`" structural test stay with LUME-27.

**Health.** `/health`'s public group adds `db`, so it answers `DOWN` (503) when the database can't be reached. Readiness is left to LUME-30.

**Tests.**
- `TestDatabase` starts one Postgres 18 container per run, shared through `@ServiceConnection`. An init script creates `lume_owner` and `lume_app` the way Terraform does in production. Migrations run once as `lume_owner`; tests connect as `lume_app`.
- `WebTest` is the base for HTTP tests. `HealthTest` moves onto it.
- `TestModule`, in test sources only, has a `test_thing` table with `account_id`, migrated like a module's.
- The tests:
  - A row of one account can't be read, updated or deleted from another account's transaction, and can't be inserted carrying another account's id.
  - Reading outside any account, or with no account set, fails loudly with each message.
  - Flyway ran as `lume_owner` and the app connects as `lume_app`.
  - `/health` is `DOWN` when the database is unreachable.
  - The database checks from `tenancy.md`: no table with `account_id` lacks a policy, every table without one is on the list of tables that belong to no account, views are `security_invoker`, and no function is `SECURITY DEFINER`. Both lists start empty in this task.

`UseCaseTest` comes with the dispatcher (LUME-25), `TestClock` with jobs (LUME-26) and `FakeFileStore` with files (LUME-31).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before starting: this task builds the account part of the transaction hook (`@InAccount`, `@OutsideAccount`, the aspect, the transaction manager); LUME-27 adds the command id and claims. The test bases here are `TestDatabase`, `WebTest` and `TestModule`. The database checks from `tenancy.md` come in here. `lume_app` gets `USAGE`, DML on tables, `USAGE` on sequences and `EXECUTE` on functions, per schema.
<!-- SECTION:NOTES:END -->
