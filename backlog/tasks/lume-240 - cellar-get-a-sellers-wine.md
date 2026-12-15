---
id: LUME-240
title: 'cellar: get a seller''s wine'
status: To Do
assignee: []
created_date: '2026-12-15T00:44:53Z'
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
- [ ] #1 Anyone reads one published wine in one language, chosen as listing does, with `Content-Language` and `Vary: Accept-Language`
- [ ] #2 A draft, another seller's wine or a missing one answers 404 `cellar.wine.not_found`; an unknown seller answers 404 `cellar.seller.not_found`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
