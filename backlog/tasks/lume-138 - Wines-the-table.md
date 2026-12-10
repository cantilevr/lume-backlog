---
id: LUME-138
title: 'Wines: the table'
status: Done
assignee: []
created_date: '2026-12-08T15:25:40Z'
updated_date: '2026-12-10T20:21:00Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-137
  - LUME-134
type: feature
project: lume-console
ordinal: 113000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `docs/pages/wines.md` (Catalogue's rows). Builds `WineTable`, `WineThumbnail` with the No photo bottle icon until photos come, and Load more. The rows aren't links yet: LUME-146 makes them links to the wine's page.

Designs: `#wines`, `#wines-more`, `#wines-loading-more`, `#wines-load-more-failed`.

Docs to update: doc-4, the seller's flow: wines: the table.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The table lists the wines with their status, and the status filter narrows them, kept in the address (`?status=`). Load more fetches the next page.
- [x] #2 The price column shows the cheapest format's price, with its size, "12,50 € · 750 ml", and is empty without formats. A wine without a vintage shows "NV", and one without a name "No name".
- [x] #3 A wine's name shows in your language when the account has it, otherwise in its main one. The states show as designed, in both languages, and an end-to-end test lists wines made through the API. It adds the end-to-end helper `addWine` (`e2e/support/wines.ts`): a signed-in `POST` through the `/api` proxy, with an `Idempotency-Key`.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/wines.md` (Calls, the table, its states and text), `docs/patterns/data.md` (loading, infinite queries), `docs/patterns/errors.md` (the reference), `docs/patterns/language.md` (money), `docs/patterns/testing.md`, and the Wines design (`lume-designs`, `src/console/cellar/Wines.tsx`): [`#wines`](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#wines), [`#wines-more`](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#wines-more), [`#wines-loading-more`](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#wines-loading-more), [`#wines-load-more-failed`](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#wines-load-more-failed), and, agreed, [`#wines-no-match`](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#wines-no-match) for the status filter.

```mermaid
flowchart TB
  route["routes/.../cellar/wines/index.tsx<br/>validateSearch: status DRAFT or PUBLISHED, anything else dropped<br/>loaderDeps: status, so loadWines(queryClient, accountId, status)"]
  hook["api/use-wines.ts: useWines(accountId, status)<br/>infinite query, limit=50, count=true on the first page, after= the next"]
  page["WinesPage"]
  filters["WineFilters: ToggleGroup All, Drafts, Published<br/>navigates to ?status=, All drops it"]
  table["WineTable: DataTable with media<br/>name, producer, region, vintage, status, price"]
  thumb["WineThumbnail: Thumbnail 40px, the bottle icon"]
  more["Load more: useDelayedPending's spinner<br/>FailureAlert with the reference under the table when it fails"]
  route --> page
  page --> hook
  page --> filters
  page -->|"128 wines"| table
  table --> thumb
  page --> more
```

- **The status filter** is in the address, `?status=DRAFT|PUBLISHED`; a value that isn't one is dropped. The loader depends on it, so changing it behaves as a page change: the list stays, then the skeleton after 300 ms (agreed).
- **Empty**: no wines and no filter is "No wines yet", as now; a status filter matching nothing is "No wines match these filters." with "Clear filters", which goes back to All (agreed: brought forward from LUME-159, which extends it to the other filters).
- **The count**, "128 wines", is the first page's `total`, above the table.
- **The name** is in your language if the account has it and the wine is named in it, else in the account's main one, else "No name", muted; a name in a language the account removed never shows (agreed).
- **The price** is the cheapest offer's, by its cents, as `Intl` money, with its size: "12,50 € · 750 ml", "1,5 l" from 1000 ml, and "6 × 750 ml" for more than one unit, as the design (agreed); nothing without offers. **The vintage** is "NV" when empty. **The status** is a "Draft" outline `Badge` or a "Published" one.
- **Load more** shows while there's a next page; it's disabled at once and shows its spinner after `useDelayedPending`'s delay; a failure shows `FailureAlert` under the table, "Couldn't load more wines. Try again.", with the reference when `referenceOf` gives one, and Load more stays.
- `WinesSkeleton` gains the filters' place and `DataTableSkeleton` with media. The rows aren't links yet (LUME-146).
- **Tests**: the page (filter, address, count, empty states, load more and its failure, Portuguese, axe), `WineTable`, `WineThumbnail`, `WineFilters`, `useWines`; end to end, `e2e/support/wines.ts`' `addWine`, a signed-in `POST` through `/api` with an `Idempotency-Key`, and a test listing wines added through the API.
- **Docs**: `wines.md` (the price's units and litres, the status-only "No wines match", the name rule's fallback, `sizeWithUnits`), and `testing.md`'s end-to-end list.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Hook.** `useWines(accountId, status)` returns:
  - the wines and the first page's `total`;
  - `hasMore`, `loadMore`, `isLoadingMore`;
  - `loadMoreFailure`, from `isFetchNextPageError`.

  A suspense query throws only when it has no data, so a failed next page leaves the rows on screen. The reference shows only when `referenceOf` gives one: a 5xx, no answer, or a code only a bug in Console can cause.
- **Status in the query.** It's sent only when set, so "All" has its own cache entry with no `status` key. Next pages carry it as well.
- **The address.** The route's `validateSearch` keeps `status` only when it's `DRAFT` or `PUBLISHED`. `loaderDeps` makes a filter change a page change. `WineFilters` navigates with the current search merged in, so LUME-159's filters will stay when the status changes.
- **Formats.**
  - Money and numbers go through `platform/i18n/formats.ts` (`formattedMoney`, `formattedNumber`) with `pt-PT` or `en-GB`, from the new `localeOf`. Portuguese puts a no-break space before "€".
  - Volume is "750 ml", or "1,5 l" from 1000 ml. A case is `sizeWithUnits`, "6 × 750 ml".
- **New `ui/` parts.**
  - `PagedList` holds the count above the list, and the failure and the centred "Load more" under it. A page can't hold HTML or `className`, so this needed a part.
  - `ToggleGroupSkeleton` is the filters' place in `WinesSkeleton`, a bar one control tall.
- **`WineThumbnail`** passes `photoUrl` to `Thumbnail`. That's always `null` until photos arrive (LUME-154), so the bottle icon shows.
- **Page tests.** MSW can't route by query string, so they answer `/cellar/wines` with one handler keyed on `after` or `status` (`answerWines`). It can also hold an answer until released, as `answerOnRelease` does.
- **E2E `addWine`.** It sends `page.request.post` through `/api` with the browser's session cookie. Its `Idempotency-Key` is `randomUUID()`, which the API accepts as a UUID of any version.
- **Fresh review.** Fixed:
  - given/when/then markers in the rule and format tests;
  - the spinner test no longer races the clock;
  - types written out instead of derived;
  - Portuguese tests split so each proves its own text;
  - a test for the skeleton on a filter change;
  - docs: a filter change as a page change (`wines.md`, `data.md`), the next-page failure (`errors.md`), `formattedNumber` (`language.md`), next pages' `count=false` (`wines.md`).

  Also fixed, though it was already wrong: `errors.md` said Console always sends 200 at a time; it's "at most 200".
- **CI flake (agreed to fix here).** In the `ui` browser project, Vite found the app's dependencies mid-run and reloaded. Whichever test file was loading at that moment failed: `input.test.tsx`, `page.test.tsx`, `toggle.test.tsx`. It also hit LUME-137, and failed this branch four times. The fix lists those dependencies in the `ui` project's `optimizeDeps.include`, documented in `testing.md`. CI's log no longer shows the reload.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/32
<!-- SECTION:FINAL_SUMMARY:END -->
