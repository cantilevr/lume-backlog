---
id: LUME-251
title: 'cellar: list the sellers'
status: To Do
assignee: []
created_date: '2026-12-15T00:45:23Z'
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
