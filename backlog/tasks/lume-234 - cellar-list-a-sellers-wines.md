---
id: LUME-234
title: 'cellar: list a seller''s wines'
status: Done
assignee: []
created_date: '2026-12-15T00:44:38Z'
updated_date: '2026-12-15T19:34:00Z'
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
- [x] #1 Anyone reads a seller's published wines a page at a time, in the list's order, filtered by producer, region or grape, case and accents ignored; drafts never show
- [x] #2 Each wine is in the first of the seller's languages `Accept-Language` accepts, else the main one, said by `Content-Language` with `Vary: Accept-Language`
- [x] #3 A text missing in that language falls back to the seller's other language, and a text in a language the seller removed never shows
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
`GET /cellar/sellers/{address}/wines`: a seller's published wines, a page at a time, in one language. Built from cellar `use-cases/list-seller-wines.md`, `application.md` (the public views in one language), `web.md` (`PublicWineResponse`) and `patterns/paging.md`. `ids` and `cellar.ids.too_many` are left for the Cart milestone.

**listing**
- The front door's `TranslatedText` gains `shownIn(language, languages)`, the same rule as the domain copy's. The test that checks both copies agree covers it too. `listing/application.md` says the copy has it.

**cellar, application**
- `CellarPermissions.CATALOGUE_LIST`, `cellar:catalogue:list`, held by the anonymous actor.
- `InLanguage<T>(language, value)`, a view: what a public view answers, with the language it's in, so the controller says it in `Content-Language` even on an empty page. Get a seller's wine (LUME-240) will answer `InLanguage<PublicWineView>`.
- `PublicWineView` and `PublicOfferView`, `from(record, language, sheetUrl)`: each text `shownIn(language, record.languages)`. The sheet URL comes from `FileIntake.publicUrl`, as in `ListWines`.
- `ListSellerWines : QueryUseCase<Query, InLanguage<Page<PublicWineView>>>`, not `ForAccount`. The query holds `address`, `PageRequest`, `producer`, `region`, `grape` and `accepted: List<Language>`. It calls `SellerReader.resolve`, which answers 404 `cellar.seller.not_found` when it finds no seller. The language is the first of `accepted` that's one of the seller's languages, else the main one. Then it reads `WineReader.page(account, page, WineQuery(status = PUBLISHED, filters))`.

**cellar, web**
- `SellerController.listSellerWines`: `after`, `limit`, `producer`, `region`, `grape` (trimmed, as `WineFiltersRequest` does), and `Accept-Language`. It parses that header in `q` order and keeps the primary tags that are one of our languages. A header it can't parse counts as absent. It answers `PageResponse<PublicWineResponse>` (`PublicWineResponsePage` in the spec), with `Content-Language` and `Vary: Accept-Language`, and is in the `public` spec. `openapi.json` is regenerated.

**Tests**
- `ListSellerWinesTest` (use case, real database): only published wines, in the list's order, a page at a time. Filters match case and accents ignored. No seller, or Cellar off, gives a 404. The language choice covers: the `Accept-Language` order, a language the seller doesn't have, and a seller with one language. A text falls back to the seller's other language, and a text in a removed language never shows.
- `ListSellerWinesWebTest`: the parameters and the header reach the query; `Content-Language` and `Vary` are sent; a malformed header is ignored; paging refusals.
- `CellarPermissionsTest`: `CATALOGUE_LIST` is anonymous.
- `TranslatedText` copies agree on `shownIn`.

**Docs**: `list-seller-wines.md` (the query answers `InLanguage`, the class diagram, the flow), `application.md` (`InLanguage` in the views, `CATALOGUE_LIST`), `web.md` (a malformed `Accept-Language` is ignored), `listing/application.md` (the copy's `shownIn`), and `cellar/README.md` if it lists the use case's state.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: the chosen language reaches the controller in a generic `InLanguage<T>` wrapper; `shownIn` is added to listing's front-door `TranslatedText`; a malformed `Accept-Language` is treated as absent, never refused.
- `Locale.LanguageRange.parse` keeps `q=0` ranges, which mean "not acceptable", so `AcceptedLanguages` drops them. A wildcard `*` matches none of our languages, so it counts as no preference.
- The controller returns a `ResponseEntity` that adds `Vary: Accept-Language` to the `Vary` the CORS filter already writes (`Origin`, …), rather than overwriting it. That also keeps the method to detekt's five parameters.
- `PublicWineFiltersRequest` is the catalogue's own filters, without `status`, so `?status=` is ignored there. It trims them itself, as `WineFiltersRequest` does.
- A published wine whose name is left only in a removed language still shows that name, as `application.md` says for the two race exceptions. The other texts follow `shownIn` strictly.
- `get-seller-wine.md` now says its query answers `InLanguage<PublicWineView>`, as agreed, so LUME-240 starts from it.
- Review, all settled in one round. The changes:
  - The query has no defaults, so a caller can't leave out `accepted`.
  - `PublicWineFiltersRequest.trimmed()` replaces the shared `internal` helper.
  - The use case passes the seller's languages into `PublicWineView.from`, so the language chosen and the texts' fallback read the same languages, and `Content-Language` can't disagree with the texts.
  - `page.total` is passed through.
  - A web test checks that `?status=` is ignored.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/101
<!-- SECTION:FINAL_SUMMARY:END -->
