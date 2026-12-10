---
id: LUME-136
title: Wines' shell
status: In Progress
assignee: []
created_date: '2026-12-08T15:25:35Z'
updated_date: '2026-12-10T14:27:00Z'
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
- [ ] #1 Cellar's sidebar entry opens Wines, which says "No wines yet" in an account with none.
- [ ] #2 An end-to-end test opens Wines in a new account.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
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
- **The sidebar**: Wines links to `/cellar/wines`, and stays marked on the pages under it.
- **`features/cellar`**: `api/use-wines.ts`, `winesQuery(accountId)`: a TanStack Query infinite query on `GET /cellar/wines?limit=50&count=true`, the next page from `next`; `loadWines` for the route and `useWines` for the page, with `useSuspenseInfiniteQuery`. `pages/wines-page.tsx`, `WinesPage`: `Page`, `PageHeader` "Wines", and, when the first page has no wines, `PageMessage` with the `Wine` icon, "No wines yet" and `noWinesBodyEarly`, "Add your first wine.", with no action yet (Add a wine comes with its page, LUME-141). With wines it shows the header alone until LUME-138 brings the table (agreed). `WinesSkeleton`: the header's skeleton; the filters' and the rows' come with them. `index.ts` exports them.
- **Text**: `wines`, `noWinesTitle` and `noWinesBodyEarly` in `cellar`'s locales.
- **Tests**: the page's (No wines yet, the header alone with wines, no `axe` violations); the route's (`/cellar` goes to Wines, the title, the breadcrumb); the sidebar's (Wines opens `/cellar/wines`); the end-to-end test opens Wines from the sidebar in a new account and sees "No wines yet", replacing the one that opened Cellar.
- **Docs**: `shell.md` (only `/cellar`'s Product off and No access have a section without a page now), `testing.md` (the end-to-end row), `features.md` (`features/cellar`'s files).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: Wines loads the list now, rather than always saying "No wines yet" until LUME-138.
- Agreed: "No wines yet" is `PageMessage` as it is, with no border; the design draws it framed.
- Agreed: with wines, Wines shows its header alone until LUME-138.
<!-- SECTION:NOTES:END -->
