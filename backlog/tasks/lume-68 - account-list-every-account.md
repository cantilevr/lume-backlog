---
id: LUME-68
title: 'account: list every account'
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-04T20:46:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-67
type: feature
project: lume-api
ordinal: 68000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3: Products and the admin list.

Built from: lume-api docs/modules/account/use-cases/list-accounts.md, patterns/paging.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 GET /admin/accounts lists every account with its owners' emails (IdentityApi.ownersOf) and products, paged with a cursor
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/modules/account/use-cases/list-accounts.md` and `patterns/paging.md`, with `account/application.md`, `persistence.md`, `web.md`, `identity/application.md`, `persistence.md`, `patterns/tenancy.md` and `platform/command/command-log.md`. Paging (`PageRequest`, `Cursor`, `Page`, `PageResponse`, `PageSchemas`), the `ACCOUNTS_LIST` permission and `@EveryAccount` already exist.

Agreed before building (the docs said otherwise, or left it open):

- `account_product` is read across accounts in an `@EveryAccount` transaction: a new account migration replaces its `in_account` with one whose `using` reads `app.admin` first in a `CASE`, its `with check` the standard one. `afterMigrate.sql` is unchanged (it skips a table that has `in_account`); `TenancyRulesTest` accepts that one other shape of `in_account`, without naming the table. Writes stay held to the account; an `@EveryAccount` transaction is read-only.
- Owners are read in a second, `@OutsideAccount` transaction, not in the page's (an `@OutsideAccount` method can't join an `@EveryAccount` transaction), with `IdentityApi.ownersOf(accounts)`, plural: one query for the page. Each account's owners sorted by email.
- Names sort as `GET /accounts` does: a nondeterministic ICU collation, `pt` at primary strength, created in the account migration, with an index on `(name collate it, id)`.
- The page is one query: accounts with their products, by `(name, id)` after the cursor, `limit + 1`; the total a separate count, only for `?count=true`.

Building:

- `account` migration `V2`: the collation, the index, `account_product`'s `in_account`. jOOQ regenerated.
- `AccountRepository.page(request) : Page<Account>`, decoding and building the cursor (sort `name`, no filters), and `count()`; `AccountReader.page(request)` `@EveryAccount`, adding the total when asked; `AccountReader.ownersOf(accounts)` `@OutsideAccount`.
- `identity`: `MembershipRepository.ownersOf(accounts) : Map<AccountId, List<Email>>`, memberships joined to `person`; `PersonReader.ownersOf` and `IdentityApi.ownersOf(accounts)`.
- `ListAccounts` query use case, `ACCOUNTS_LIST`, answering `Page<AdminAccountView>`; `AdminAccountView` in `application/view/`.
- `AdminAccountController`: `GET /admin/accounts` with `after`, `limit`, `count`, answering `PageResponse<AdminAccountResponse>`, refusing the paging codes; `openapi-admin.json` regenerated.
- Tests: the use case (order with case and accents, paging across pages without skips or repeats, the cursor, the total, owners and products, an account with no products); the web (shape, 422 for a bad limit and cursor, 401 without the admin key, `count`); the tenancy rules and a write refused across accounts in an `@EveryAccount` transaction.
- Docs: `list-accounts.md`'s flow, `account/application.md`, `persistence.md`, `identity` (`ownersOf(accounts)`), `modules/README.md`, `patterns/tenancy.md`.

```mermaid
sequenceDiagram
  autonumber
  participant Ctl as AdminAccountController
  participant UC as ListAccounts
  participant Rd as AccountReader
  participant Repo as AccountRepository
  participant Id as IdentityApi
  participant DB as Postgres
  Ctl->>UC: ask(ListAccounts.Query(page))
  UC->>Rd: page(request) @EveryAccount
  Rd->>Repo: page(after, limit + 1)
  Repo->>DB: accounts and array_agg(products), by name collate pt-primary, id
  opt count=true
    Rd->>Repo: count()
  end
  Rd-->>UC: Page<Account>
  UC->>Rd: ownersOf(ids) @OutsideAccount
  Rd->>Id: ownersOf(accounts)
  Id->>DB: owners' emails of those accounts, one query
  UC-->>Ctl: Page<AdminAccountView>
```
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Each account's products come as an array from a sub-select (`array(select product ...)`), not `array_agg` over a join: still one query, and the limit and the name index apply to the accounts alone.
- `afterMigrate.sql` enables row-level security only on a table it gives `in_account`. Since V2 writes `account_product`'s own `in_account`, on a fresh database it would never be enabled, so V2 enables it itself (a no-op on a database migrated before).
- Agreed while building: two restrictive policies hold `account_product`'s update and delete to the standard check. Without them, `in_account`'s `using` would let a writable transaction with `app.admin` update or delete another account's products; only the read-only rule on `@EveryAccount` would stand in the way. With them no write reads `app.admin`, as on `account`. `TenancyRulesTest` requires both wherever `in_account` reads `app.admin`; checked to fail without the delete one.
- Postgres prints a policy's `CASE` over several lines, so `TenancyRulesTest` compares it with whitespace collapsed.
- `owners` refer to the spec's `email` schema.
- The test database is shared across tests, so the use-case tests start from a cursor just before a name prefix of their own, and the last-page test uses a name that sorts after Latin ones (`龘 última`).
- After a fresh-context review: the update policy is tested where only it can refuse: a transaction in an account with `app.admin` set by hand can't move another account's products into its own (in an `@EveryAccount` transaction, `with check` refuses any update first). `TenancyRulesTest` checks for a restrictive update and a restrictive delete policy, not for any two. Both checked to fail without the update policy. `persistence.md` says how to rebuild `account_by_name` after an ICU upgrade changes the collation's order.
- After review, agreed: the ICU collation doesn't quite match `GET /accounts`' Java collator (ICU counts spaces and hyphens, word by word, and sorts `Ø`/`Đ` as `o`/`d`). Accepted, since they're different screens; `list-accounts.md` and `persistence.md` say so.
- To check on staging: the V2 migration runs on DigitalOcean's managed Postgres (it needs ICU for `create collation`), and `GET /admin/accounts` answers.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/41
<!-- SECTION:FINAL_SUMMARY:END -->
