---
id: LUME-234
title: 'cellar: list a seller''s wines'
status: To Do
assignee: []
created_date: '2026-12-15T00:44:38Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-233
type: feature
project: lume-api
ordinal: 192000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Shared catalogue, A seller's catalogue opens.

Built from cellar `use-cases/list-seller-wines.md`, `application.md` (Views: the public views in one language), `web.md` (`PublicWineResponse`), `patterns/paging.md`.

`ids` and `cellar.ids.too_many` come with the Cart milestone.

The class diagram it carries:

```mermaid
classDiagram
  class SellerController {
    +GET /cellar/sellers/[address]/wines
  }
  class ListSellerWines {
    <<QueryUseCase>>
    +permission CATALOGUE_LIST
    +execute(Query) Page~PublicWineView~
  }
  class ListSellerWines_Query {
    +String address
    +PageRequest page
    +String? producer
    +String? region
    +String? grape
    +List~Language~ accepted
  }
  class CellarPermissions {
    CATALOGUE_LIST  anonymous
  }
  class PublicWineView {
    +ListingId id
    +String producer
    +String name
    +String? region
    +List~String~ grapes
    +Int? vintage
    +Int alcohol
    +String? notes
    +List~PublicOfferView~ offers
    +String? photoUrl
    +String? sheetUrl
  }
  class PublicOfferView {
    +OfferId id
    +String? label
    +Int volumeMl
    +Int units
    +Money price
  }
  class PublicWineResponse
  class PublicOfferResponse
  SellerController ..> ListSellerWines_Query : Accept-Language
  SellerController ..> PublicWineResponse : Content-Language, Vary
  PublicWineResponse --> PublicOfferResponse
  ListSellerWines ..> ListSellerWines_Query
  ListSellerWines --> SellerReader : resolve
  ListSellerWines --> WineReader : page(account, request, WineQuery(status = PUBLISHED))
  ListSellerWines ..> PublicWineView : TranslatedText.shownIn(language, languages)
  PublicWineView --> PublicOfferView
```

The sequence diagram it carries:

```mermaid
sequenceDiagram
  autonumber
  participant L as lume-cellar
  participant D as Dispatcher
  participant UC as ListSellerWines
  participant SR as SellerReader
  participant A as AccountApi
  participant Rd as WineReader
  L->>D: GET /cellar/sellers/[address]/wines?producer=..., Accept-Language, as the anonymous actor
  D->>D: cellar:catalogue:list, held by everyone, and no product check without an account
  D->>UC: execute(query)
  UC->>SR: resolve(address)
  SR->>A: byAddress(address), outside any account, then get(account)
  alt no account, or Cellar off
    UC-->>L: 404 cellar.seller.not_found
  end
  UC->>Rd: page(account, request, published, the filters), in that account
  UC->>UC: the first of the account's languages Accept-Language accepts, else the main one
  UC-->>L: 200, a page of PublicWineView, Content-Language, Vary: Accept-Language
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Anyone reads a seller's published wines a page at a time, in the list's order, filtered by producer, region or grape, case and accents ignored; drafts never show
- [ ] #2 Each wine is in the first of the seller's languages `Accept-Language` accepts, else the main one, said by `Content-Language` with `Vary: Accept-Language`
- [ ] #3 A text missing in that language falls back to the seller's other language, and a text in a language the seller removed never shows
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
