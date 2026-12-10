---
id: LUME-133
title: 'cellar: list the wines, and one wine'
status: In Progress
assignee: []
created_date: '2026-12-08T15:25:28Z'
updated_date: '2026-12-10T09:57:00Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-132
type: feature
project: lume-api
ordinal: 108000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `use-cases/list-wines.md` (status only; the other filters come in slice 6) and `get-wine.md`. Builds `ListWines`, `GetWine`, `WineQuery`, `WineReader`'s `page`, `WineRepository`'s `page` and `count` (`ListWines` calls `count`), and `WineController`'s `GET`s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `GET .../cellar/wines` answers the account's wines by producer, region and vintage, empty values last, paged, with `?status=`, and with `?count=true` answering `total`.
- [ ] #2 `GET .../cellar/wines/{wineId}` answers the wine, or 404 `cellar.wine.not_found`, another account's wine included. An unknown `?status=` is 400 `request.field.malformed`.
- [ ] #3 The name, the tasting notes and each format's label come back with every translation, those in a language the account doesn't have included.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `use-cases/list-wines.md` (status only; the other filters come with LUME-157), `get-wine.md`, cellar `web.md`, `application.md` and `persistence.md`, and `platform/web/paging.md`.

- **`WineQuery`** in `application/service/`, holding only `status` for now (agreed): LUME-157 adds `producer`, `region` and `grape`, and the cart adds `ids`.
- **`WineRepository.page(request, query)` and `count(query)`**: the keyset is `producer collate cellar.pt_primary`, `region collate cellar.pt_primary`, `vintage`, then `id`, each `nulls last`, as the `wine_list_order` index is. The page's grapes are read in one query, in `position` order. The cursor's sort is `producer-region-vintage` and its filters are `{"status": ...}` when one is given, so a cursor from another status is `paging.cursor.invalid`. `count` uses the same `where`.
- **`WineReader.page(account, request, query)`**, in one read-only transaction: the page, then `count` only with `?count=true` (as `AccountReader.page` does), the listings in one `ListingApi.getAll` in the page's order, and the account's languages with `AccountApi.get`.
- **`ListWines`**, `cellar:wines:list`, `Query(account, page, query) : Query<Page<WineView>>, ForAccount`. **`GetWine`**, `cellar:wines:view`, `Query(account, wine) : Query<WineView>, ForAccount`, through the existing `WineReader.get`, which answers 404 `cellar.wine.not_found` for another account's wine too. Both answer `WineView.from(record, sheetUrl = null)`: the sheet comes with LUME-155.
- **Web:** `WineController`'s `GET /accounts/{accountId}/cellar/wines`, `?after=`, `?limit=`, `?count=`, and `?status=` bound as `WineStatus?` (agreed), so an unknown value is the machinery's 400 `request.field.malformed` on `status` and the spec shows `enum: [DRAFT, PUBLISHED]`. It answers `PageResponse.of(page, WineResponse::of)`, `WineResponsePage` in the spec. `GET /accounts/{accountId}/cellar/wines/{wineId}` answers `WineResponse`. `openapi.json` regenerated.
- **Tests:**
  - `ListWinesTest`: the order (empty values last; case and accents ignored), paging across empty producers, `?status=`, `?count=true`, a cursor from another status, Cellar off, no permission, every translation.
  - `GetWineTest`: the wine with every translation, another account's wine, Cellar off, no permission.
  - The web tests stay thin: the page's and the wine's shape, an unknown `status`, a bad `limit`, 404.
  - `WineRepositoryTest`: `page` and `count`.
- **Docs:** cellar `persistence.md` (`page` and `count` now exist) and `list-wines.md`'s flow (the `count` step).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: `?status=` binds as `WineStatus?`; `WineQuery` holds only `status` until LUME-157.
<!-- SECTION:NOTES:END -->
