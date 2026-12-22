---
id: LUME-335
title: 'cellar: a seller''s wines by id'
status: Done
assignee: []
created_date: '2026-12-22T19:16:22Z'
updated_date: '2026-12-22T19:56:00Z'
labels:
  - cellar
milestone: m-5
dependencies: []
type: feature
project: lume-api
ordinal: 279000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
lume-cellar's cart reads its wines afresh, today's prices included, in one call.

Built from cellar `use-cases/list-seller-wines.md` (`ids`, its refusals, the flow), `application.md` (`WineQuery.ids`), `web.md` (`PublicWineFiltersRequest.ids`) and `patterns/paging.md`.

- `ids` is bound as strings and each one parsed on its own, so a bad one is refused on `ids[i]`; the spec still says an array of `uuid`, `maxItems` 50, and the PR updates `web.md`'s diagram to the bound type.
- With `?ids=`, `after` and `limit` are bound as usual (a `limit` that isn't a number is still refused by its binding) but not validated as paging and not passed on: `?ids=…&limit=999` or `&after=garbage` answers as if they were absent. The PR says so in `list-seller-wines.md`, deletes its "`ids` comes with the Cart milestone" bullet, and adds the ids refusals to its flow.

The class diagram it carries:

```mermaid
classDiagram
  class SellerController {
    +GET /cellar/sellers/[address]/wines?ids=
    +listSellerWines() @Refuses IDS_TOO_MANY, the malformed id
  }
  class PublicWineFiltersRequest {
    +String? producer
    +String? region
    +String? grape
    +List~String~? ids
    +trimmed() PublicWineFiltersRequest
  }
  class ListSellerWines_Query {
    +String address
    +PageRequest page
    +String? producer
    +String? region
    +String? grape
    +Set~ListingId~? ids
    +List~Language~ accepted
  }
  class WineQuery {
    +WineStatus? status
    +String? producer
    +String? region
    +String? grape
    +Set~ListingId~? ids
  }
  class CellarErrors {
    IDS_TOO_MANY  cellar.ids.too_many, max 50
  }
  class WineRepository {
    +page(account, request, WineQuery) id in ids
  }
  SellerController ..> PublicWineFiltersRequest
  SellerController ..> ListSellerWines_Query : each id parsed on its own
  SellerController ..> CellarErrors
  ListSellerWines ..> ListSellerWines_Query
  ListSellerWines --> WineReader : page(account, request, WineQuery(status = PUBLISHED, ids))
  WineReader --> WineRepository
```

The sequence diagram it carries:

```mermaid
sequenceDiagram
  autonumber
  participant L as lume-cellar
  participant C as SellerController
  participant D as Dispatcher
  participant UC as ListSellerWines
  participant SR as SellerReader
  participant Rd as WineReader
  L->>C: GET /cellar/sellers/[address]/wines?ids=..., Accept-Language
  alt an id that isn't a UUID
    C-->>L: 400 request.malformed, request.field.malformed on ids[i]
  else more than 50 ids
    C-->>L: 422 request.invalid on ids, cellar.ids.too_many, max 50
  end
  C->>D: the query with the ids, as the anonymous actor, after and limit not passed on
  D->>UC: execute(query)
  UC->>SR: resolve(address)
  alt no account, or Cellar off
    UC-->>L: 404 cellar.seller.not_found
  end
  UC->>Rd: page(account, request, WineQuery(status = PUBLISHED, ids)), with the other filters
  UC-->>L: 200, the published ones among the ids, in the list's order, next null
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Anyone reads, by `?ids=`, up to 50 of a seller's wines in one answer: only that seller's published ones, in the list's order, combined with any other filter
- [x] #2 With `?ids=`, `?after=` and `?limit=` are ignored and `next` is `null`
- [x] #3 More than 50 ids is refused, 422 `request.invalid` on `ids` with `cellar.ids.too_many`, `max` 50; an id that isn't a UUID, 400 `request.malformed` with `request.field.malformed` on `ids[i]`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- **Web.** `PublicWineFiltersRequest` gains `ids: List<String>?`, bound as strings, its spec an array of `uuid` with `maxItems` 50. `SellerController.listSellerWines` parses each id on its own: any that isn't a UUID is refused 400 `request.malformed`, `request.field.malformed` on `ids[i]`, every bad one listed; over 50 ids, 422 `request.invalid` on `ids`, `cellar.ids.too_many` with `max` 50. With `ids`, `after` and `limit` stay bound (a non-numeric `limit` is still a binding failure) but aren't checked as paging: the query gets a first-page `PageRequest`, which the repository ignores.
- **Platform.** `Malformed` gains `errors: List<FieldError>` (empty by default), rendered by `Problems.of` with its code, so the controller can throw the 400 with its field; `error/errors.md` follows (agreed with the user).
- **Application.** `CellarErrors.IDS_TOO_MANY`; `WineQuery.ids: Set<ListingId>?`; `ListSellerWines.Query.ids`, passed into `WineQuery(PUBLISHED, …, ids)`.
- **Persistence.** `JooqWineRepository.page`: with ids, `id in ids` combined with the other filters, in the list's order, no cursor, no limit, `next` null.
- **Docs.** `list-seller-wines.md`: drop the "comes with the Cart milestone" bullet, say `after`/`limit` aren't validated with ids, add the ids refusals and `SellerController` to the flow; `web.md`'s diagram to `List<String>? ids`; `SellerController`'s refusals.
- **Tests.** Repository (ids, combined with filters, other account's and unpublished left out, order, ignores cursor and limit), use case, controller/web (400 on `ids[i]`, 422 over 50, `limit=999`/`after=garbage` ignored), `Problems` for `Malformed` with errors; spec regenerated.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **`Malformed` carries field errors** (agreed with the user): nothing could raise a 400 with a field from a controller. Only a query throws one, so the command log's stored refusal is left as it was.
- **Strict UUIDs:** each id must be a UUID's canonical text, case ignored, as identity's `AgentController` checks its ids; a shared helper would be a separate refactor.
- **`?ids=` with no value** binds as an empty list and answers no wine, `next` null (agreed with the user), not the first page.
- **A single value is split on commas** by Spring's list binding, so `?ids=a,b` is two ids; documented as is (agreed with the user). A mix, `?ids=a,b&ids=c`, is malformed on `ids[0]`.
- **With ids, the controller passes a fixed first page** (limit 50, no cursor), which `JooqWineRepository.page` ignores: one query, no cursor, no limit, `next` null.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/151
<!-- SECTION:FINAL_SUMMARY:END -->
