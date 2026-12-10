---
id: LUME-139
title: The home's Cellar card
status: In Progress
assignee: []
created_date: '2026-12-08T15:25:43Z'
updated_date: '2026-12-10T20:26:00Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-138
  - LUME-134
type: feature
project: lume-console
ordinal: 114000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `docs/pages/home.md` and `docs/patterns/features.md` (`app/modules.ts`). Builds `ModuleCard` and `CellarCard`. Its "Add a wine" comes with that page, LUME-141.

Designs: `#home-cellar`, `#home-cellar-empty`, `#home-cellar-failed`.

Docs to update: doc-4, the seller's flow: the home's Cellar card.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 With Cellar on and `cellar:wines:list`, the home shows the card with "12 published, 3 drafts" and "Open Cellar", to Wines, or "No wines yet." when there are none.
- [ ] #2 Without `cellar:wines:list`, or while Cellar is off, there's no card.
- [ ] #3 If the counts can't load, the card says so and the rest of the home shows. The counts refresh when you come back to the tab.
- [ ] #4 An end-to-end test signs in to an account the seed made with Cellar on, and sees its card.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/home.md` (Calls, the card, its states and text), `docs/patterns/features.md` (`app/modules.ts`, `ModuleCard`), `docs/patterns/data.md`, `docs/patterns/access.md` (`hasModule`), `docs/patterns/testing.md`, and the Home design (`lume-designs`, `src/console/cellar/Other.tsx`): [`#home-cellar`](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#home-cellar), [`#home-cellar-empty`](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#home-cellar-empty), [`#home-cellar-failed`](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#home-cellar-failed). "Add a wine" in the empty card comes with that page (LUME-141), and the shared link with Shared catalogue.

```mermaid
sequenceDiagram
  autonumber
  participant R as Home route (app)
  participant M as app/modules.ts
  participant Q as Query cache
  participant API as lume-api
  participant H as HomePage (account)
  participant C as CellarCard (cellar)
  R->>M: each module with hasModule(product)
  M->>Q: loadCard = loadWineCounts: prefetchQuery, which never throws
  Note over R: HomeSkeleton, with a ModuleCardSkeleton per module you have
  Q->>API: GET .../cellar/wines?status=PUBLISHED&limit=1&count=true
  Q->>API: GET .../cellar/wines?status=DRAFT&limit=1&count=true
  alt both answer
    API-->>Q: their totals
  else no answer or a 5xx
    API-->>Q: the error stays in the cache; onError still runs (Sentry, 401, 403)
  end
  R->>H: the modules, as a prop
  H->>C: each card whose module you have
  C->>Q: useWineCounts: useQuery, read by its status
  alt counts
    C-->>H: "12 published, 3 drafts", Open Cellar
  else none
    C-->>H: "No wines yet.", Open Cellar
  else failed
    C-->>H: "Couldn't load the wines."; the rest of the home shows
  end
  Note over C,Q: back to the tab past 30 s: refetched (refetchOnWindowFocus)
```

- **`ui/ModuleCard`** (shadcn's `Card`, as the design): an icon, the module's name, a line of figures, a bar while they load, and a link in its footer through `asChild`. **`ModuleCardSkeleton`** for the home's skeleton (agreed).
- **`cellar`'s `api/use-wine-counts.ts`**: `wineCountsQuery`, one query making both calls, keyed under the wine list's key so invalidating every wine list catches it; `loadWineCounts` prefetches it; `useWineCounts` reads it with `useQuery` (`retryOnMount` off), answering the counts, a failure, or loading (agreed: an exception to `useSuspenseQuery`, so a failure stays in the card).
- **`CellarCard`**, from `cellar`'s `index.ts`: "Cellar", "12 published, 3 drafts" (plural keys, agreed: "1 published, 1 draft"), "No wines yet." when both are 0, "Couldn't load the wines." on a failure, and "Open Cellar" to Wines.
- **`app/modules.ts`**: `[{ product: "cellar", card: CellarCard, loadCard: loadWineCounts }]` (agreed: only what this task needs). The home route's loader loads each module's card you have; its `pendingComponent` passes how many to `HomeSkeleton`; it passes the modules to `HomePage`, which draws each card whose module you have. `HomeModule`'s type is `account`'s, so `account` still imports no product.
- **Tests**: the home page (the card with Cellar on and `cellar:wines:list`; none without it, or with Cellar off; a failure keeps the rest of the home; axe); `CellarCard` (counts, none, failed, refreshing on coming back to the tab, plurals, Portuguese); `ModuleCard`; `useWineCounts`; end to end, a new account's home shows its card.
- **Docs**: `home.md` (text keys, skeleton), `features.md` (`modules.ts`' shape, `ModuleCardSkeleton`), `data.md` (the home card's exception to `useSuspenseQuery`, and the home's skeleton now shows), `testing.md`'s end-to-end list.
<!-- SECTION:PLAN:END -->
