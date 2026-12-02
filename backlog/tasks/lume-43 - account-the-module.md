---
id: LUME-43
title: 'account: the module'
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-02T20:04:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-42
type: feature
project: lume-api
ordinal: 43000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: lume-api docs/patterns/modules.md, patterns/tenancy.md, modules/shared/values.md; modules/account/README.md, domain.md, application.md, persistence.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The account module has its table with row-level security, and AccountPermissions declares every permission in account/application.md
- [x] #2 AccountApi.get returns name, logo URL, WhatsApp and products
- [x] #3 Its ProductGate and AccountDirectory replace NoProductGate and NoAccountDirectory
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
`account` is created as the template module, from `modules/account/` and `patterns/modules.md`, `tenancy.md` and `shared/values.md`. It builds only what the acceptance criteria need; the other use cases bring the rest.

- **Domain**: `Account` with `open(id, name, now)` and `turnOn(product)` (answering whether anything changed, refusing a module that isn't a product); `AccountName` (trimmed, 1 to 80) and `PhoneNumber` (spaces removed, international form); `AccountErrors` in `domain/error/`.
- **Permissions**: `AccountPermissions`, a `DeclaredPermissions`, declaring all 11 permissions in `application.md` with who holds each (admin, person, roles, system).
- **Persistence**: `V1__create_account.sql`:
  - `account.account` (no `account_id`), with row-level security: one `FOR SELECT` policy written as a `CASE` (`app.admin` lets every row through; otherwise `id = current_account()`), and insert, update and delete policies held to `id = current_account()`, so the admin setting widens reads only.
  - `account.account_product`, primary key `(account_id, id)`, `account_id` referencing `account.account(id)`, unique `(account_id, product)`, a check constraint listing the 14 product keys; `in_account` and the history trigger come from `afterMigrate.sql`.
  - The history trigger on `account.account`, attached by this migration; `platform.record_change` takes the account from the row's `account_id`, or `current_account()` when the row has none.
  - `AccountRepository` (`find`, `ids`, `insert`) and `JooqAccountRepository`, with jOOQ classes generated from the `account` schema.
- **A new transaction mark**: `@EveryAccount` and `TransactionAccount.Every`, setting `app.account_id` to `outside` and `app.admin`, for reads of the account table across accounts only: the account directory now, the admin list with LUME-68. Cleanups stay account by account.
- **Services and the front door**: `AccountReader.get` (`@InAccount`, refusing `account.account.not_found`), `find`, and `openIds` (`@EveryAccount`); `LogoFiles.publicUrl`; `AccountApi.get` returning `AccountSummary` (name, logo URL, WhatsApp, products); `AccountApiImpl` implementing `AccountApi`, `ProductGate` and `AccountDirectory`. `platform`'s `NoProductGate`, `NoAccountDirectory` and their auto-configurations are removed.
- **Tests**: `anAccount()`, writing in a command; tests for the value types, the policies, the history rows for both tables, the product constraint matching `Module`'s products, `AccountApi.get`, `hasProduct`, `openAccounts`, and that the gates are account's.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: `@EveryAccount` for the directory, limited to the account table (cleanups stay account by account, since no other table reads `app.admin` and one transaction per account keeps failures and locks to that account); the two-policy shape; the history trigger falling back to `current_account()`; only what the criteria need; a test tying the product constraint to `Module`.
- The trigger's fallback is a new platform migration, `V6__record_change_without_account_id.sql`, replacing the function; `V4` is already deployed.
- `@EveryAccount` joins only a transaction across every account, and nothing else joins one: an `@EveryAccount` read inside an account's transaction would otherwise see only that account, silently.
- `NoProductGate`, `NoAccountDirectory`, `SecurityDefaults`, `JobsDefaults` and the auto-configuration imports file are removed, as LUME-42 removed the fallback chain: `account` always provides both now. Their two tests go with them; `AccountApiTest` checks the beans are account's. `DeleteOldCommandsTest`'s own directory is now `@Primary`.
- `account_product` rows take `id` from `uuidv7()` and `turned_on_at` from the account's `openedAt` on insert; turning a product on later (LUME-67) will need its own time.
- `TenancyRulesTest`'s "every other policy is for select only" checked every table, not only those with `account_id` as its name and `tenancy.md` say; it now filters on `account_id`, so `account.account`'s write policies pass.
- The policy's `CASE` relies on Postgres evaluating the `current_account()` sub-select lazily: on an empty table nothing is read, so an outside read of an empty table doesn't fail. The test creates a row first.
- `PhoneNumber` takes E.164: `+`, a first digit 1–9, 8 to 15 digits in all. The docs only said "international form"; E.164 was agreed.
- Review (fresh-context reviewer), all seven findings fixed:
  - An `@OutsideAccount` or unmarked method could join an `@EveryAccount` transaction and pick up `app.admin`; it's now refused, and the contradicting sentence in `command-log.md` is fixed.
  - Tests for the account table's insert, delete and update-`WITH CHECK` policies; checked by loosening the insert policy, which the new test catches.
  - A test that the context's `PermissionCatalogue` knows account's permissions.
  - Tests that `app.admin` ends with its transaction, and that an every-account transaction is outside any account.
  - A Konsist rule: an `@EveryAccount` method is read-only, with no `@InAccount` parameter and no `@OutsideAccount`.
  - Doc drift: `LogoFiles.publicUrl` returns a `URI`; `account_product`'s key in the diagram; `openAccounts`'s order is tested.
  - The history trigger falls back to `current_account()` only when the row has no `account_id` key, not when it's null.
- The fixture's default id uses the system clock: a Kotlin default argument on a proxied bean is evaluated against the proxy, whose injected fields are null.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/24
<!-- SECTION:FINAL_SUMMARY:END -->
