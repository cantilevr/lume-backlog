---
id: LUME-68
title: 'account: list every account'
status: In Progress
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-04T20:16:00Z'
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
- [ ] #1 GET /admin/accounts lists every account with its owners' emails (IdentityApi.ownersOf) and products, paged with a cursor
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/modules/account/use-cases/list-accounts.md` and `patterns/paging.md`, with `account/application.md`, `persistence.md`, `web.md`, `identity/application.md`, `persistence.md`, `patterns/tenancy.md` and `platform/command/command-log.md`. Paging (`PageRequest`, `Cursor`, `Page`, `PageResponse`, `PageSchemas`), the `ACCOUNTS_LIST` permission and `@EveryAccount` already exist.

Agreed before building (the docs said otherwise, or left it open):

- `account_product` is read across accounts in an `@EveryAccount` transaction: a new account migration replaces its `in_account` with one whose `using` reads `app.admin` first in a `CASE`, its `with check` the standard one. `afterMigrate.sql` is unchanged (it skips a table that has `in_account`); `TenancyRulesTest` accepts that one other shape of `in_account`, without naming the table. Writes stay held to the account; an `@EveryAccount` transaction is read-only.
- Owners are read in a second, `@OutsideAccount` transaction, not in the page's (an `@OutsideAccount` method can't join an `@EveryAccount` transaction), with `IdentityApi.ownersOf(accounts)`, plural: one query for the page. Each account's owners sorted by email.
- Names sort as `GET /accounts` does: a nondeterministic ICU collation, `pt` at primary strength, created in the account migration, with an index on `(name collate it, id)`.
- The page is one query: accounts joined to their products with `array_agg`, by `(name, id)` after the cursor, `limit + 1`; the total a separate count, only for `?count=true`.

Building:

- `account` migration `V2`: the collation, the index, `account_product`'s `in_account`. jOOQ regenerated.
- `AccountRepository.page(after: Position?, limit) : List<Account>` and `count()`; `AccountReader.page(request) : Page<Account>` `@EveryAccount`, building the cursor (sort `name`, no filters); `AccountReader.ownersOf(accounts)` `@OutsideAccount`.
- `identity`: `MembershipRepository.ownersOf(accounts) : Map<AccountId, List<PersonId>>`, or joined to `person` for the emails; `PersonReader.ownersOf` and `IdentityApi.ownersOf(accounts) : Map<AccountId, List<Email>>`.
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
