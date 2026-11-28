---
id: LUME-24
title: 'platform: persistence and tenancy'
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-28T19:48:00Z'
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
- [x] #1 Flyway migrates on start as `lume_owner`, and every request and job runs as `lume_app`
- [x] #2 A row carrying one account's id can't be read or written from another account's call, through row-level security, proven by a test
- [x] #3 Tests run against a real Postgres from Testcontainers, sharing one container, with the test base classes in platform/testing/testing.md
- [x] #4 /health answers DOWN when the database can't be reached
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `patterns/tenancy.md`, `modules/platform/persistence/persistence.md`, `patterns/testing.md`, `modules/platform/testing/testing.md`, `patterns/metrics.md` and `modules/platform/command/command-log.md`.

**Dependencies.** Spring Boot's jOOQ and AspectJ starters, Flyway's core (no Boot starter, since its single run would be turned off anyway), the Postgres driver (with `flyway-database-postgresql`), and Testcontainers' Postgres module and Boot's `RestTestClient` for tests. No jOOQ code generation yet: `platform` has no table of its own in this task, so generation comes with the first one (LUME-27's `command`).

**Migrations, as `lume_owner`.**
- `PlatformMigrations` runs one Flyway per schema, each with its own history table: first `platform`, then every `Module` entry whose migrations exist, from `com/lumeserve/api/<module>/internal/adapter/persistence/migration/`. It takes `spring.flyway.user`/`password`; Boot's own Flyway support isn't on the classpath.
- `platform`'s `V1` creates the `platform` schema and `platform.current_account()`. It raises one error outside any account and a different one when `app.account_id` was never set.
- One `afterMigrate.sql`, `platform`'s, in `platform/persistence/callback/`, runs after every schema's migrations; every Flyway run lists its location. It does two things:
  - gives every table with `account_id` and no policy RLS (`ENABLE`, not `FORCE`, so `lume_owner` skips it as tenancy.md says) and the standard policy, `in_account`, `account_id = platform.current_account()`;
  - grants `lume_app` `USAGE` on the schema, `SELECT/INSERT/UPDATE/DELETE` on its tables, `USAGE` on its sequences, and `EXECUTE` on its functions.

**Requests and jobs, as `lume_app`.** `spring.datasource.*` stays `lume_app`, so every request and job runs as it.

**The account per transaction.**
- `@InAccount` marks a `@Transactional` method's account parameter; `@OutsideAccount` marks a method that acts on no account.
- `InAccountAspect` runs before the transaction opens and hands the account (or "outside") to `LumeTransactionManager`.
- `LumeTransactionManager` (a `JdbcTransactionManager`) sets `app.account_id` with `set_config(..., true)` in `prepareTransactionalConnection`, or marks the transaction outside.
- `app.command_id`, claims and the "exactly one `@InAccount`" structural test stay with LUME-27.

**Health.** `/health`'s public group adds `db`, so it answers `DOWN` (503) when the database can't be reached. Readiness is left to LUME-30.

**Tests.**
- `TestDatabase` starts one Postgres 18 container per run and hands Spring a `JdbcConnectionDetails` as `lume_app` (not `@ServiceConnection`; see the notes). An init script creates `lume_owner` and `lume_app` the way Terraform does in production. Migrations run once as `lume_owner`; tests connect as `lume_app`.
- `WebTest` is the abstract base for HTTP tests, taking `RestTestClient` through the constructor. `HealthTest` moves onto it, with the UP and DOWN cases as two `@Nested` classes.
- `TestModule`, in `platform.testing.fixtures.module` (test sources only), has a `widget` table with `account_id`, migrated by `TestModuleMigration` like a module's. Fixtures are `@TestComponent`s, so component scanning leaves them out.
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
- `@ServiceConnection` can't be used: it connects as the container's own user, a superuser, which skips every policy. Agreed instead: `TestDatabase` gives Spring a `JdbcConnectionDetails` as `lume_app`, and Flyway's user and password as `lume_owner`. An init script creates both roles and grants `lume_owner` `CREATE` on the database, as Terraform and the grant Job do. `testing.md` is updated.
- One setting, `app.account_id`, carries both cases: an account's id, or `outside` for `@OutsideAccount`. `current_account()` raises "read outside any account" for `outside`, and "read before any account was set" when it's empty or was never set. After a transaction-local setting ends, Postgres reads it back as an empty string, not null, so both count as never set.
- `InAccountAspect` runs at the highest precedence, so it wraps Spring's transaction interceptor. It hands the account over through a `ScopedValue`, which `LumeTransactionManager` reads in `prepareTransactionalConnection`, after auto-commit is off. A Kotlin `AccountId` parameter reaches the aspect as its raw `UUID`, since value classes are unboxed in the JVM signature, so the aspect accepts either.
- Each schema has its own Flyway run and keeps its history in its own `flyway_schema_history`. `lume_app`'s rights on it are revoked, and the tenancy checks skip it. `platform`'s migrations are under `com/lumeserve/api/platform/persistence/migration/`; a module's come from `<module>/internal/adapter/persistence/migration/`, only for `Module` entries where it exists. Today that's none.
- Flyway connects with the JDBC address from `JdbcConnectionDetails`, not through the app's `DataSource`. That's what lets `HealthWithoutDatabaseTest` swap the `DataSource` for an unreachable one while migrations still run.
- jOOQ code generation waits for the first table of `platform`'s own (LUME-27). `Widgets` writes plain SQL through `DSLContext`.
- Every `@SpringBootTest` now needs the database, so `OpenApiTest`, `ProblemHandlerTest` and `ClockConfigTest` import `TestDatabase`. `HealthTest` moves onto `WebTest`. One container serves the whole run (checked: a single "Container postgres:18-alpine started" per `./gradlew test`).
- Agreed in review: one shared `afterMigrate.sql` instead of a copy per module, so the policy and grants have one source and `TestModule` exercises the real one. The test module's table is `widget`.
- Agreed in review: `membership` gets its own `across_accounts` policy (`using (true)`) in identity's migration, instead of a list of tables with no policy, so `platform` never names it. `TenancyRulesTest` has no exception list.
- Fixed after a fresh review: a nested call joining a transaction in another account was silently run in the outer account; a `REQUIRES_NEW` or programmatic transaction inherited the outer account; and `@InAccount` accepted any UUID-shaped parameter. Now the handover serves only the transaction its method opens (`AccountHandover`), `LumeTransactionManager` keeps a stack of the accounts of open transactions so the aspect refuses joining another account's, and the aspect checks once per method, through kotlin-reflect, that the marked parameter is an `AccountId`. `InAccountTest` covers each; all three fail against the earlier hook.
- Agreed in review, round 2: every table with `account_id` gets `in_account` for every command (the shared `afterMigrate.sql` adds it where missing), and any other policy must be `FOR SELECT`; `membership` will have `in_account` plus `across_accounts FOR SELECT using (true)`. `TenancyRulesTest` checks both, and fails on materialized views; it accepts every spelling of `security_invoker`. The policy calls `(select platform.current_account())`, once per query.
- Hikari's connection timeout is 5 seconds (was 30), so `/health` answers DOWN within 5 seconds when the database stops answering; requests waiting for a connection fail as fast. Caching the health answer was dropped: a cached probe isn't a probe.
- `MigrationsDetector`, registered in `META-INF/spring.factories`, tells Spring Boot that `Migrations` initializes the database, so jOOQ and JDBC wait for it. Nothing reads the database at startup yet; LUME-26 and LUME-39 will.
- `spring.jooq.sql-dialect: postgres`, so jOOQ doesn't connect at startup to find the dialect.
- `@InAccount` must be a non-null `AccountId`. Its failures, like the aspect's join check, are bugs, not refusals: they stay `IllegalStateException`, answered 500 `server.error` with no detail.
- Removed after review: `DatabaseRolesTest` and `MigrationsTest`, judged low value. Added: `a row can't be moved to another account`.
- Production already passes `SPRING_FLYWAY_USER`/`PASSWORD` and `SPRING_DATASOURCE_USERNAME`/`PASSWORD` from Terraform's Secret (`lume-infra` `terraform/kubernetes.tf`).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/8
<!-- SECTION:FINAL_SUMMARY:END -->
