---
id: LUME-240
title: 'cellar: get a seller''s wine'
status: Done
assignee: []
created_date: '2026-12-15T00:44:53Z'
updated_date: '2026-12-15T19:51:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-234
type: feature
project: lume-api
ordinal: 198000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 4 of Cellar: Shared catalogue, A wine's page.

Built from cellar `use-cases/get-seller-wine.md`, `application.md` (`WineReader.published`, Views), `web.md` (`PublicWineResponse`).

The class diagram it carries:

```mermaid
classDiagram
  class SellerController {
    +GET /cellar/sellers/[address]/wines/[wineId]
  }
  class GetSellerWine {
    <<QueryUseCase>>
    +permission CATALOGUE_VIEW
    +execute(Query) PublicWineView
  }
  class GetSellerWine_Query {
    +String address
    +ListingId wine
    +List~Language~ accepted
  }
  class CellarPermissions {
    CATALOGUE_VIEW  anonymous
  }
  class WineReader {
    +published(@InAccount account, id) WineRecord
  }
  SellerController ..> GetSellerWine_Query : Accept-Language
  SellerController ..> PublicWineResponse : Content-Language, Vary
  GetSellerWine ..> GetSellerWine_Query
  GetSellerWine --> SellerReader : resolve
  GetSellerWine --> WineReader : published
  GetSellerWine ..> PublicWineView
```

The sequence diagram is `application.md`'s "A buyer opens a wine on the shared link".

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Anyone reads one published wine in one language, chosen as listing does, with `Content-Language` and `Vary: Accept-Language`
- [x] #2 A draft, another seller's wine or a missing one answers 404 `cellar.wine.not_found`; an unknown seller answers 404 `cellar.seller.not_found`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
`GET /cellar/sellers/{address}/wines/{wineId}`: one published wine, in one language, for anyone. Built from cellar `use-cases/get-seller-wine.md`, `application.md` (`WineReader.published`, the views, "A buyer opens a wine on the shared link") and `web.md` (`PublicWineResponse`, the public endpoints' language). The docs already describe it all; nothing in them changes.

**cellar, application**
- `CellarPermissions.CATALOGUE_VIEW`, `cellar:catalogue:view`, held by the anonymous actor.
- `WineReader.published(account, id)`: one read-only transaction, like `get`, that answers 404 `cellar.wine.not_found` when the wine is missing or a draft. It uses `WineRepository.find` and checks the status, so no new repository method.
- The language choice ("the first of the seller's languages the query accepts, else the main one") moves from `ListSellerWines` onto `Seller` (`seller.languageFor(accepted)`), so both public use cases choose the same way.
- `GetSellerWine : QueryUseCase<Query, InLanguage<PublicWineView>>`, not `ForAccount`. The query holds `address`, `wine: ListingId` and `accepted: List<Language>`. It calls `SellerReader.resolve`, which answers 404 `cellar.seller.not_found` when it finds none. Then it reads `WineReader.published` in that account and builds `PublicWineView.from` with the sheet URL from `FileIntake.publicUrl`, as listing does.

**cellar, web**
- `SellerController.getSellerWine`: `address`, `wineId` (a UUID, as the other wine paths), and `Accept-Language` through `AcceptedLanguages`. It answers `PublicWineResponse` with `Content-Language` and `Vary: Accept-Language`, documented in the spec as listing does. `openapi.json` is regenerated.

**Tests**
- `GetSellerWineTest` (use case, real database): reads a published wine whole, in one language; a draft, a missing wine and another seller's wine are 404 `cellar.wine.not_found`; no account, or Cellar off, is 404 `cellar.seller.not_found`; the language choice and the text fallback; a signed-in person reads it too.
- `GetSellerWineWebTest`: 200 with no session, the path and header reach the query, `Content-Language` and `Vary`, both 404s.
- `WineReaderTest`: `published` answers a published wine, refuses a draft and a missing one.
- `CellarPermissionsTest`: `CATALOGUE_VIEW` is anonymous.

**Docs**: `application.md` (`Seller.languageFor`; the flow "A buyer opens a wine on the shared link") and `use-cases/get-seller-wine.md` (the query and its class diagram). The rest already describes the endpoint, the reader and the permission.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `WineReader.published` reuses `WineRepository.find` and checks the status in the reader, so no new repository method. It is `@InAccount`, so another seller's wine is not found, as a missing one and a draft are.
- The language rule moved from `ListSellerWines` onto `Seller.languageFor(accepted)`, so both public wine use cases choose the same way; `application.md` names it.
- A wine id that isn't a UUID is the platform's 400 `request.malformed` on `wineId`, as on the other wine paths; the use case's refusals table doesn't list it, like `get-wine.md`.
- `get-seller-wine.md` gained the class diagram the task carries, and a fuller account of the query, like `list-seller-wines.md`.
- Review, all settled in one round:
  - The flow in `application.md` now shows the language step, `get(account)` after `byAddress`, and the headers; it said "the buyer's language", wrong for a seller with one language. Fixed.
  - The empty first commit stays: the workflow opens the draft from it, and the squash merge drops it.
  - No second unreadable-`Accept-Language` web test: the header is read as in listing, and `AcceptedLanguagesTest` covers the parsing.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/102
<!-- SECTION:FINAL_SUMMARY:END -->
