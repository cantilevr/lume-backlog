---
id: LUME-248
title: 'Catalogue: the filters'
status: In Progress
assignee: []
created_date: '2026-12-15T00:45:15Z'
updated_date: '2026-12-16T14:01:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-247
type: feature
project: lume-cellar
ordinal: 206000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 7 of Cellar: Shared catalogue, Filter and scroll.

Built from lume-cellar `pages/catalogue.md` (the filters). Designs: `#catalogue`, `#catalogue-no-match`.

Docs to update: doc-4, "Where it's used": lume-cellar's row.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Producer, region and grape are selects of the seller's values, "All" first; Apply works without JavaScript, and they apply at once with it
- [ ] #2 A filter matching nothing shows "No wines match these filters." with "Clear filters"
- [ ] #3 An end-to-end test applies a filter, with and without JavaScript
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `pages/catalogue.md` (the filters), `patterns/layout.md` (`FilterBar`, `EmptyState`), `patterns/rendering.md` and the designs `#catalogue` and `#catalogue-no-match`.

- **The seller's values.** `shop`'s `Seller` gains `filters`, `{ producers, regions, grapes }`, which `getSeller` maps from `SellerResponse.filters`.
- **The filters in the address.** `catalogue`'s model gets `Filters`, `{ producer?, region?, grape? }`, read from the page's `searchParams`: each one's first value, and an empty value counts as none, as "All" sends it. `listWines` takes them and passes them to `GET /cellar/sellers/{address}/wines`.
- **The form.** `catalogue`'s `WineFilters` renders a new `ui/` component, `FilterBar`. It's a Client Component built on Next.js's `Form`, a GET to `/{address}`, with a hidden `lang` when the page isn't in the seller's main language. It has three native `<select>`s, Producer, Region and Grape, each "All" first and then the seller's values. Native selects work without JavaScript; the design's shadcn `Select` needs it. Without JavaScript, Apply sends the form; Apply is inside `<noscript>`, so a buyer with JavaScript never sees it. With JavaScript, a change submits the form (`requestSubmit`), and `Form` turns that into a client-side navigation that keeps the scroll. A filter's change drops `after`, so it starts from the first 24.
- **Agreed with the user:** a value the seller doesn't have, `?region=Dão`, shows in its select as one more option, selected. While any filter is set, the bar has a ghost "Clear filters" link to the catalogue without filters (keeping `?lang=`), as the design shows.
- **No wines match.** With a filter set and no wines, the page shows `EmptyState` with lucide's `SearchX`, "No wines match these filters." and "Clear filters", an outline `ButtonLink`. `EmptyState` gains an optional action, and its line becomes optional. With no filter and no wines, it's still "No wines here yet", and there's no `FilterBar`, as the design's `#catalogue-none` shows.
- **Words:** `producer`, `region`, `grape`, `all`, `apply`, `clearFilters` and `noMatch`, in `catalogue`'s messages.
- **Tests.**
  - `test/app/catalogue.test.tsx`: the selects' options ("All" first, then the seller's values), the selected values, the query passed to the API, the unknown value's option, the hidden `lang`, the no-match state and the clear links, and no filters for a seller with nothing published.
  - `e2e/catalogue.spec.ts`: a filter applied with JavaScript (a change, with no Apply) and without it (Apply).
- **Docs.** `pages/catalogue.md` (the filters: Clear filters in the bar, an unknown value, none when nothing's published, Apply in `noscript`), `patterns/layout.md` (`FilterBar`, `EmptyState`, `ButtonLink`), and `patterns/testing.md` where it changes.
<!-- SECTION:PLAN:END -->
