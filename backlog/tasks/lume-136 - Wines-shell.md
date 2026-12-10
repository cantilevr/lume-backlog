---
id: LUME-136
title: Wines' shell
status: Done
assignee: []
created_date: '2026-12-08T15:25:35Z'
updated_date: '2026-12-10T17:24:00Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-135
  - LUME-134
type: feature
project: lume-console
ordinal: 111000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `docs/pages/wines.md`. Builds Wines, showing only "No wines yet" for now; LUME-138 brings the table. It comes before the home's card because a typed link fails the type check until its route exists. "Add a wine" comes with its page, LUME-141.

Design: `#wines-none`.

Docs to update: doc-4, the seller's flow: opening Cellar.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Cellar's sidebar entry opens Wines, which says "No wines yet" in an account with none.
- [x] #2 An end-to-end test opens Wines in a new account.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/wines.md`, `docs/patterns/routing.md`, `docs/patterns/shell.md` and `docs/patterns/data.md`. Design: [`#wines-none`](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#wines-none).

```mermaid
flowchart TD
  nav["Sidebar: Cellar › Wines"] --> wines["/cellar/wines"]
  cellar["/cellar (index)"] -- "redirect, replace" --> wines
  layout["/cellar layout: needsModule('cellar')"] --> wines
  wines -- "loader: loadWines(queryClient, accountId)" --> q["GET /cellar/wines?limit=50&count=true<br/>(infinite query, first page only for now)"]
  q -- "pending" --> sk["WinesSkeleton: PageHeaderSkeleton for now"]
  q -- "fails" --> err["PageError, the router's default"]
  q -- "no wines" --> none["PageHeader 'Wines'<br/>+ PageMessage 'No wines yet', 'Add your first wine.'"]
  q -- "some wines" --> some["PageHeader 'Wines' only, until LUME-138"]
```

- **The route**: `cellar/wines.tsx`, its place the section Cellar and the page Wines ("Cellar › Wines"), its title "Wines · Casa Ferreira · lume", its loader `loadWines`, its pending component `WinesSkeleton`. `cellar/index.tsx` goes to `/cellar/wines`, replacing the address.
- **The sidebar**: Wines links to `/cellar/wines`.
- **`features/cellar`**: `api/use-wines.ts`, `winesQuery(accountId)`: a TanStack Query infinite query on `GET /cellar/wines?limit=50&count=true`, the next page from `next`; `loadWines` for the route and `useWines` for the page, with `useSuspenseInfiniteQuery`. `pages/wines-page.tsx`, `WinesPage`: `Page`, `PageHeader` "Wines", and, when the first page has no wines, `PageMessage` with the `Wine` icon, "No wines yet" and `noWinesBodyEarly`, "Add your first wine.", with no action yet (Add a wine comes with its page, LUME-141). With wines it shows the header alone until LUME-138 brings the table (agreed). `WinesSkeleton`: the header's skeleton; the filters' and the rows' come with them. `index.ts` exports them.
- **Text**: `wines`, `noWinesTitle` and `noWinesBodyEarly` in `cellar`'s locales.
- **Tests**: the page's (No wines yet, the header alone with wines, no `axe` violations); the route's (`/cellar` goes to Wines, the title, the breadcrumb); the sidebar's (Wines opens `/cellar/wines`); the end-to-end test opens Wines from the sidebar in a new account and sees "No wines yet", replacing the one that opened Cellar.
- **Docs**: `testing.md`: the end-to-end row, and the `aWine()` builder; `shell.md`: Cellar is a section with no page of its own, and `/cellar` has no page but Product off and No access.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: Wines loads the list now, rather than always saying "No wines yet" until LUME-138.
- Agreed: "No wines yet" is `PageMessage` as it is, with no border; the design draws it framed.
- Agreed: with wines, Wines shows its header alone until LUME-138.
- Wines' route is `cellar/wines/index.tsx`, not `cellar/wines.tsx`, so `/wines/new` and `/wines/$wineId` will be its siblings rather than children drawn inside it.
- Wines has no `beforeLoad` of its own: `/cellar`'s `needsModule` already checks `cellar:wines:list`, the permission `routing.md` gives `/wines`.
- The count is asked only with the first page (`count=true`), and the next pages go without it, as `wines.md` says ("the count comes with the first"). `use-wines.test.tsx` checks both.
- `/cellar`'s Product off and No access are drawn by the layout before its index can go to Wines, so the breadcrumb there is "Cellar" alone; at `/cellar/wines` it's "Cellar › Wines", Cellar not a link, as Settings. `shell.md` says both.
- `features.md` is left as it is: it already lists `features/cellar` and says a product is a folder in the same shape as `account`.
- From a fresh review: a Portuguese test, and the tab's title checked in the page's test rather than the route's; `shell.md` updated. The sidebar test waits for Wines to draw before checking it's marked: CI was slower than the list's load, and the mark follows the page, not the address. Wines is marked only on `/cellar/wines` itself; whoever adds a page under it decides whether it stays marked there. The list's query key is the client's own for those params (`getListWinesQueryKey`); a plain query with the same params would clash with the infinite one, which nothing does today.
- For LUME-138: `WinesSkeleton` is the header's alone; `wines.md`'s skeleton also has the filters and five rows.
- The end-to-end test couldn't run locally (the local token can't read the API's image); CI runs it. It replaces the one that opened Cellar, since opening Wines is the same path.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/30
<!-- SECTION:FINAL_SUMMARY:END -->
