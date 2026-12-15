---
id: LUME-233
title: 'cellar: get a seller'
status: To Do
assignee: []
created_date: '2026-12-15T00:44:35Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-227
  - LUME-229
  - LUME-232
type: feature
project: lume-api
ordinal: 191000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Shared catalogue, A seller's catalogue opens.

Built from cellar `use-cases/get-seller.md`, `application.md` (`SellerReader.resolve`, `WineReader.filters`, `SellerView`, `SELLERS_VIEW` held by the anonymous actor), `web.md` (`SellerController`, `SellerResponse`); account `application.md` (`byAddress`, reading `account.public_address` outside any account through `PublicAddress.parse`).

It waits for the published texts, since it opens the API's first public seller endpoint.

The class diagram it carries:

```mermaid
classDiagram
  class SellerController {
    +GET /cellar/sellers/[address]
  }
  class SellerResponse {
    +String name
    +String? logoUrl
    +String? whatsapp
    +List~String~ languages
    +FiltersResponse filters
  }
  class FiltersResponse {
    +List~String~ producers
    +List~String~ regions
    +List~String~ grapes
  }
  class GetSeller {
    <<QueryUseCase>>
    +permission SELLERS_VIEW
    +execute(Query) SellerView
  }
  class GetSeller_Query {
    +String address
  }
  class CellarPermissions {
    SELLERS_VIEW  anonymous
  }
  class SellerReader {
    +resolve(address String) Seller?
  }
  class Seller {
    +AccountId account
    +AccountSummary details
  }
  class SellerView {
    +String name
    +String? logoUrl
    +String? whatsapp
    +Languages languages
    +WineFilters filters
  }
  class WineReader {
    +filters(@InAccount account) WineFilters
  }
  class AccountApi {
    +byAddress(address) AccountId?
    +get(accountId) AccountSummary
  }
  class AccountReader {
    +byAddress(address) AccountId? @OutsideAccount
  }
  class AccountRepository {
    +findByAddress(address) AccountId?
  }
  SellerController ..> GetSeller_Query
  SellerController ..> SellerResponse
  SellerResponse --> FiltersResponse
  GetSeller ..> GetSeller_Query
  GetSeller --> SellerReader
  GetSeller --> WineReader : filters
  GetSeller ..> SellerView
  SellerReader ..> AccountApi : byAddress, get
  SellerReader --> Seller
  AccountApi ..> AccountReader
  AccountReader --> AccountRepository
```

The sequence diagram is `get-seller.md`'s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Anyone's `GET /cellar/sellers/{address}` answers the seller's name, logo, WhatsApp, languages, and the producers, regions and grapes of their published wines
- [ ] #2 An address in another case finds the seller
- [ ] #3 An unknown or invalid address, or an account with Cellar off, answers 404 `cellar.seller.not_found`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
