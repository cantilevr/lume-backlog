---
id: LUME-249
title: 'Catalogue: more wines as the buyer scrolls'
status: In Progress
assignee: []
created_date: '2026-12-15T00:45:18Z'
updated_date: '2026-12-16T14:17:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-248
type: feature
project: lume-cellar
ordinal: 207000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 7 of Cellar: Shared catalogue, Filter and scroll.

Built from lume-cellar `pages/catalogue.md` (more wines), `patterns/search.md` (`?after=`). Designs: `#catalogue-loading-more`, `#catalogue-load-more-failed`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The next 24 wines load near the grid's end, one call at a time; a spinner shows after 300 ms; a failure says so, with "Try again"
- [ ] #2 Without JavaScript, "More wines" opens the `?after=` address, noindex, follow; a refused cursor redirects to the first page with the filters
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `pages/catalogue.md` (more wines, without JavaScript), `patterns/search.md` (`?after=`, `noindex, follow`), `patterns/rendering.md` (Server Actions, the refused cursor's 307), `patterns/layout.md` and the designs `#catalogue-loading-more` and `#catalogue-load-more-failed`.

- **The API's cursor.** `listWines` takes an optional `after` and answers `{ wines, next }`, `next` the API's cursor or none at the end. A 422 `request.invalid` whose field `after` is `paging.cursor.invalid` answers "refused", for the page to redirect.
- **The Server Action.** `catalogue`'s `moreWines(address, filters, language, after)`, `"use server"`, calls `listWines` and answers `{ wines, next }`, data only. Its arguments come from the browser, so it takes only strings, and a language that's `pt` or `en`. A failure (no answer, a 5xx, a refusal) is thrown: logged and sent to Sentry through `onRequestError`, as a page's is (agreed).
- **`MoreWines`,** a Client Component in `catalogue`, renders the grid (agreed): the first 24 `WineCard`s, server-rendered, as its children, then the ones it appends, in one `CardGrid`; under it, a new `ui/` component, `LoadMore`, holding the place an `IntersectionObserver` watches (`rootMargin` 600px), the spinner, the failure and the link.
  - One call at a time: a call in flight is kept in a ref, and the observer doesn't call again until it settles; it stops when `next` is none.
  - A spinner (shadcn's `Spinner`, lucide's `Loader2`, labelled "Loading more wines") shows only once a call has taken 300 ms.
  - A failure (the action's rejection, or the network's) shows "Couldn't load more wines." with "Try again", an outline `Button`, which calls again with the same cursor; the wines loaded stay.
  - A filter's change starts again: the page keys `MoreWines` by the filters, so its state resets with the new first 24.
  - Appended cards load their photo lazily; their links carry `?lang=` as the first 24's do.
  - Its words come as props from the page, as `FilterBar`'s do.
- **Without JavaScript,** `LoadMore` holds "More wines" in `noscript`, an outline `ButtonLink` centred under the grid, to the same address with the filters, `?lang=` where needed, and `after=` the cursor.
- **The `?after=` page** is the whole catalogue (agreed): header, intro, filters, the next 24 and "More wines" while there are more, with the same title. Its metadata says `robots: noindex, follow`. A refused cursor, or one that answers no wines (agreed), redirects, 307, to the first page with the filters and `?lang=`.
- **Words:** `moreWines`, `loadingMore`, `loadMoreFailed`, `tryAgain` in `catalogue`'s messages.
- **Tests.**
  - `test/app/catalogue.test.tsx`: "More wines"'s address with the filters, `lang` and the cursor, and none at the end; the `?after=` page asks the API with `after`, and says `noindex, follow`; the first page doesn't; a refused cursor and an empty later page redirect to the first page with the filters.
  - `test/features/catalogue/more-wines.test.tsx`: `MoreWines` with the action mocked and a fake `IntersectionObserver`: it appends the next wines, calls once at a time, stops at the end, the spinner after 300 ms and not before, the failure with "Try again", which loads them.
  - `test/features/catalogue/list-wines.test.ts`: `after` and `next`, and the refused cursor.
  - `e2e/catalogue.spec.ts`: a seller with more than 24 wines; scrolling loads the rest; without JavaScript, "More wines" opens the next page.
- **Docs.** `pages/catalogue.md` (MoreWines owns the grid, its words as props, the `?after=` page, the empty later page), `patterns/rendering.md` (the empty later page, the action's failure), `patterns/layout.md` (`LoadMore`, `Spinner`), `patterns/testing.md`.
<!-- SECTION:PLAN:END -->
