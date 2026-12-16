---
id: LUME-251
title: 'cellar: list the sellers'
status: Done
assignee: []
created_date: '2026-12-15T00:45:23Z'
updated_date: '2026-12-16T13:23:00Z'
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
- [x] #1 Anyone's `GET /cellar/sellers` pages the addresses of accounts with Cellar on and at least one published wine, sorted, up to 200 a page, never an account's id
- [x] #2 A cursor the list didn't make is refused on `after` with `paging.cursor.invalid`, and a limit over 200 on `limit`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
`GET /cellar/sellers`: anyone pages the public addresses of the accounts with Cellar on and at least one published wine, sorted, up to 200 a page, for lume-cellar's sitemap index. Built from cellar `use-cases/list-sellers.md` and `application.md` (`WineReader.withPublished`, `SELLERS_LIST`), account `application.md` (`addressesWith`) and `persistence.md`, `patterns/paging.md` and `patterns/tenancy.md`.

Agreed before building: `withPublished` reads `cellar.wine` in one query `@EveryAccount`, as `application.md` says, so `cellar.wine` reads `app.admin`, for published rows only. Until now only `account`, `account_product` and `account_language` read it, so tenancy, its policy tests and the Konsist rule change with it. `AccountAddress`'s id is `account`, as the task's diagram has it. The spec's schema is `StringPage`, as platform names every page.

**account**
- `AccountApi.addressesWith(product, page): Page<AccountAddress>`, with `AccountAddress(account, address)` beside `AccountSummary`.
- `AccountReader.addressesWith(product, request)`, `@Transactional(readOnly = true) @EveryAccount`.
- `AccountRepository.addressesWith(product, request)`: `public_address` joined to `account_product` on the product, sorted by address then id through `Keyset`, `limit + 1` rows, cursor sort `address`, filter `product`, so a cursor from another list or product is `paging.cursor.invalid`.

**cellar**
- Migration `V2__list_the_sellers.sql`: `cellar.wine`'s own `in_account`, `CASE WHEN app.admin = 'on' THEN status = 'PUBLISHED' ELSE <standard> END`, with the standard `with check` and the two restrictive policies on update and delete.
- `SellerRepository.withPublished(accounts): Set<AccountId>` (its own port, see the open question below), one query; `WineReader.withPublished(accounts)`, `@Transactional(readOnly = true) @EveryAccount`.
- `CellarPermissions.SELLERS_LIST`, `cellar:sellers:list`, anonymous.
- `ListSellers : QueryUseCase<Query, Page<String>>`, not `ForAccount`: `addressesWith(CELLAR, page)`, then keeps the addresses of the accounts `withPublished` answers, with the account page's `next`.
- `SellerController.listSellers`: `GET /cellar/sellers?after=&limit=`, `PageResponse<String>`; `openapi.json` regenerated.

**Tenancy rules**
- `TenancyRulesTest` accepts an `in_account` of the form `CASE WHEN app.admin THEN <read> ELSE <standard> END`, still requires the two restrictive write policies for it, and pins exactly which policies read `app.admin` and what each `in_account` lets through.
- The Konsist rule "a repository method takes the account" names `cellar`'s `SellerRepository.withPublished` as its one exception outside account and identity.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Open, for you: a port of its own, or suppress detekt.** `withPublished` first went on `WineRepository`, but detekt's `TooManyFunctions` refused it: the interface would hold 12 functions (limit 11), `JooqWineRepository` 21 (limit 20). So it's `SellerRepository`/`JooqSellerRepository`, one method, the one read in `cellar` that doesn't take the account.
  - *For the port:* no suppression; the exception lives in one small file; the name reads as "which accounts are sellers" and keeps the `Repository` suffix the Konsist rule needs.
  - *For suppression:* no extra port, class and bean beyond the task's design; `@Suppress("TooManyFunctions")` on `WineRepository` and `JooqWineRepository`, and the docs' detekt reason goes.
  - The reviewer and I both lean to the port. If you pick suppression, it's a new commit.
- Tests that read across every account can't rely on the list's contents, since the database is shared with tests running at once: each gives its sellers addresses under a prefix of its own and starts the list from a cursor just before it.
- `ListSellers` answers the account page's `next` even when it kept fewer, or no, addresses; lume-cellar reads on until `next` is empty, as `list-sellers.md` says.
- An empty set of accounts reaches `withPublished` only on an empty last page; jOOQ renders the empty `in` as false, so there's no guard.
- The address needs no collation for its order: `PublicAddress` is lowercase ASCII.
- Review, three rounds, all settled:
  - `command-log.md` still said only the account tables read `app.admin`; fixed.
  - The policy test's `THEN %` accepted any admin branch; added an exact map of what each `in_account` lets through, and the exact set of policies that read `app.admin`, whatever their name.
  - The Konsist exemption is keyed by module and method, with fixtures for the exempt method, a non-exempt one beside it, and the same method in another module.
  - `AccountApi.addressesWith` got its own tests in `AccountApiTest`.
  - Dropped the empty-set guard, its doc line and its test; dropped an assertion that couldn't fail; a diagram edge, wording and wrapping fixed.
  - Not added: an empty-last-page test, since a cursor past every address depends on the collation's order for characters outside `[a-z0-9-]`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/103
<!-- SECTION:FINAL_SUMMARY:END -->
