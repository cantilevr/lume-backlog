---
id: LUME-251
title: 'cellar: list the sellers'
status: In Progress
assignee: []
created_date: '2026-12-15T00:45:23Z'
updated_date: '2026-12-16T12:51:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-233
type: feature
project: lume-api
ordinal: 209000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 8 of Cellar: Shared catalogue, Found and previewed.

Built from cellar `use-cases/list-sellers.md`, `application.md` (`WineReader.withPublished`, `SELLERS_LIST`); account `application.md` (`addressesWith`, reading `public_address` and `account_product` across accounts); platform `web/paging.md`.

The class diagram it carries:

```mermaid
classDiagram
  class SellerController {
    +GET /cellar/sellers
  }
  class ListSellers {
    <<QueryUseCase>>
    +permission SELLERS_LIST
    +execute(Query) Page~String~
  }
  class ListSellers_Query {
    +PageRequest page
  }
  class CellarPermissions {
    SELLERS_LIST  anonymous
  }
  class AccountApi {
    +addressesWith(product, page) Page~AccountAddress~
  }
  class AccountAddress {
    +AccountId account
    +String address
  }
  class AccountReader {
    +addressesWith(product, request) Page~AccountAddress~ @EveryAccount
  }
  class WineReader {
    +withPublished(accounts) Set~AccountId~ @EveryAccount
  }
  SellerController ..> ListSellers_Query
  ListSellers ..> ListSellers_Query
  ListSellers ..> AccountApi : addressesWith(CELLAR, page)
  ListSellers --> WineReader : withPublished(accounts)
  AccountApi ..> AccountAddress
  AccountApi ..> AccountReader
```

The sequence diagram is `list-sellers.md`'s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Anyone's `GET /cellar/sellers` pages the addresses of accounts with Cellar on and at least one published wine, sorted, up to 200 a page, never an account's id
- [ ] #2 A cursor the list didn't make is refused on `after` with `paging.cursor.invalid`, and a limit over 200 on `limit`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
`GET /cellar/sellers`: anyone pages the public addresses of the accounts with Cellar on and at least one published wine, sorted, up to 200 a page, for lume-cellar's sitemap index. Built from cellar `use-cases/list-sellers.md` and `application.md` (`WineReader.withPublished`, `SELLERS_LIST`), account `application.md` (`addressesWith`) and `persistence.md`, `patterns/paging.md` and `patterns/tenancy.md`.

Agreed before building: `withPublished` reads `cellar.wine` in one query `@EveryAccount`, as `application.md` says, so `cellar.wine` reads `app.admin`, for published rows only. Today only `account`, `account_product` and `account_language` read it, so tenancy, its policy test and the Konsist rule change with it. `AccountAddress`'s id is `account`, as the task's diagram has it.

**account**
- `AccountApi.addressesWith(product, page): Page<AccountAddress>`, with `AccountAddress(account, address)` beside `AccountSummary`.
- `AccountReader.addressesWith(product, request)`, `@Transactional(readOnly = true) @EveryAccount`.
- `AccountRepository.addressesWith(product, request)`: `public_address` joined to `account_product` on the product, sorted by address then id through `Keyset`, `limit + 1` rows, cursor sort `address`, filter `product`, so a cursor from another list or product is `paging.cursor.invalid`.

**cellar**
- Migration `V2__list_the_sellers.sql`: `cellar.wine`'s own `in_account`, `CASE WHEN app.admin = 'on' THEN status = 'PUBLISHED' ELSE <standard> END`, with the standard `with check` and the two restrictive policies on update and delete.
- `WineRepository.withPublished(accounts): Set<AccountId>`, one query; `WineReader.withPublished(accounts)`, `@Transactional(readOnly = true) @EveryAccount`.
- `CellarPermissions.SELLERS_LIST`, `cellar:sellers:list`, anonymous.
- `ListSellers : QueryUseCase<Query, Page<String>>`, not `ForAccount`: `addressesWith(CELLAR, page)`, then keeps the addresses of the accounts `withPublished` answers, with the account page's `next`.
- `SellerController.listSellers`: `GET /cellar/sellers?after=&limit=`, `PageResponse<String>`; `openapi.json` regenerated.

**Tenancy rules**
- `TenancyRulesTest` accepts an `in_account` of the form `CASE WHEN app.admin THEN <read> ELSE <standard> END`, and still requires the two restrictive write policies for it.
- The Konsist rule "a repository method takes the account" names `WineRepository.withPublished` as its one exemption outside account and identity.

**Tests**
- `ListSellersTest` (real database): sorted addresses of accounts with Cellar on and a published wine; leaves out Cellar off, no published wine (drafts only), no address; pages with `next`, a page that keeps fewer than its limit still has `next`; never an account id; a cursor from another list is refused on `after`; anyone, signed in or not.
- `ListSellersWebTest`: 200 without a session, `after`/`limit` reach the query, a limit over 200 is refused on `limit`, a bad cursor on `after`.
- `WineReaderTest`: `withPublished` across accounts, drafts don't count. A tenancy test that an `@EveryAccount` transaction sees only published wines and can write none.
- `CellarPermissionsTest`: `SELLERS_LIST` is anonymous.

**Docs**: `patterns/tenancy.md` (the exception names `cellar.wine`), `conventions.md` if it states the Konsist rule's scope, account `application.md` (`AccountAddress.account`) and `persistence.md` (`addressesWith`), cellar `application.md`, `persistence.md` (the policy, `withPublished`), `web.md` and `use-cases/list-sellers.md`.
<!-- SECTION:PLAN:END -->
