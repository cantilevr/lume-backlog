---
id: LUME-233
title: 'cellar: get a seller'
status: In Review
assignee: []
created_date: '2026-12-15T00:44:35Z'
updated_date: '2026-12-15T18:47:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from cellar `use-cases/get-seller.md`, `application.md`, `web.md`, `persistence.md`, and account `application.md` and `persistence.md`.

**account**
- `AccountRepository.findByAddress(address: PublicAddress): AccountId?`, in `JooqAccountRepository`, over `account.public_address` (its `across_accounts` select policy already exists).
- `AccountReader.byAddress(address: PublicAddress)`, read-only, `@OutsideAccount`.
- `AccountApi.byAddress(address: String): AccountId?`, in `AccountApiImpl`: `PublicAddress.parse(address)`, none for an invalid one, else the reader.

**cellar**
- `CellarPermissions.SELLERS_VIEW` (`cellar:sellers:view`), held by the anonymous actor.
- `CellarErrors.SELLER_NOT_FOUND`, `cellar.seller.not_found`.
- `WineFilters` (producers, regions, grapes) in `application/port`; `WineRepository.filters(account)` in `JooqWineRepository`: `select distinct on` the value in `cellar.pt_primary` over the account's published wines (and their grapes), ordered by that value, newest `created_at`, `id`, as `suggest` is, with no prefix and no limit.
- `WineReader.filters(@InAccount account)`, read-only.
- `SellerReader.resolve(address: String): Seller?` in `application/service`, no transaction of its own: `AccountApi.byAddress`, then `AccountApi.get`; none without an account or with Cellar off. `Seller(account, details: AccountSummary)`.
- `GetSeller` query use case, `Query(address: String)`, not `ForAccount`: resolve, else `NotFound(SELLER_NOT_FOUND)`; then `WineReader.filters`; answers `SellerView(name, logoUrl, whatsapp, languages, filters)` in `application/view`.
- `SellerController` with `GET /cellar/sellers/{address}`, answering `SellerResponse` with `FiltersResponse`; refuses `cellar.seller.not_found`. OpenAPI spec regenerated.

**Tests**
- `GetSellerTest`: anonymous reads name, logo, WhatsApp, languages (main first) and filters from published wines only, deduplicated in `pt_primary` order; a mixed-case address finds the seller; unknown, invalid, and Cellar off are each `cellar.seller.not_found`; a seller with no published wines answers empty filters.
- `WineRepositoryTest` for `filters`; account test for `byAddress` (found, other case, unknown, invalid).
- `GetSellerWebTest`: 200 with the body with no session; 404 `cellar.seller.not_found`.
- `CellarPermissionsTest` updated for the anonymous permission.

**Docs**: cellar README/use-case already describe it; `persistence.md`'s list of repository methods that exist gains `filters`; account `persistence.md` likewise for `findByAddress` if it lists them.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `AccountApi.byAddress` didn't exist yet: this task adds it through the account layers (`AccountRepository.findByAddress`, `AccountReader.byAddress` `@OutsideAccount`), as account's `application.md` and `persistence.md` already describe. The `across_accounts` select policy on `account.public_address` was already in V4.
- `WineRepository.filters` shares `suggest`'s query (`distinctValues`): `select distinct on` the value in `cellar.pt_primary`, newest `created_at` then `id`, with the condition (prefix, or published) and an optional limit. It also leaves out null values, which only matters for regions, since a published wine may have none; `suggest` already excluded them through its non-empty prefix.
- detekt's 20-function cap: `JooqWineRepository.sourceOf` and `JooqAccountRepository`'s `productOf`/`languagesOf(keys)` (pure, no database) moved into their companion objects.
- No `Accept-Language`/`Content-Language` on this endpoint: `get-seller.md` names none (the wine endpoints' docs do), and nothing in `SellerResponse` is translated. **Open, for you:** `web.md`'s "The public endpoints answer in one language … `Content-Language` … `Vary: Accept-Language`" reads as covering this endpoint too, so the doc and code disagree on paper. The reviewer and I propose rewording it to "The public wine endpoints …" in this PR; say if you'd rather this endpoint sent the headers.
- The task waits for the published texts (LUME-227, the home page, in lume-site, is still To Do): this pull request shouldn't merge until it's done.
<!-- SECTION:NOTES:END -->
