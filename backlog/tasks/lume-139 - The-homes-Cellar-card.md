---
id: LUME-139
title: The home's Cellar card
status: Done
assignee: []
created_date: '2026-12-08T15:25:43Z'
updated_date: '2026-12-10T21:03:00Z'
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
- [x] #1 With Cellar on and `cellar:wines:list`, the home shows the card with "12 published, 3 drafts" and "Open Cellar", to Wines, or "No wines yet." when there are none.
- [x] #2 Without `cellar:wines:list`, or while Cellar is off, there's no card.
- [x] #3 If the counts can't load, the card says so and the rest of the home shows. The counts refresh when you come back to the tab.
- [x] #4 An end-to-end test signs in to an account the seed made with Cellar on, and sees its card.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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
  M->>Q: loadCard = loadWineCounts, a prefetchQuery, which never throws
  Note over R: HomeSkeleton, with a ModuleCardSkeleton per module you have
  Q->>API: GET .../cellar/wines?status=PUBLISHED&limit=1&count=true
  Q->>API: GET .../cellar/wines?status=DRAFT&limit=1&count=true
  alt both answer
    API-->>Q: their totals
  else no answer, a 5xx, or no total
    API-->>Q: the error stays in the cache, and onError still runs (Sentry, 401, 403)
  end
  R->>H: the modules, as a prop
  H->>C: each card whose module you have
  C->>Q: useWineCounts, a useQuery
  alt it has counts
    C-->>H: "12 published, 3 drafts", Open Cellar
  else the counts are 0 and 0
    C-->>H: "No wines yet.", Open Cellar
  else it failed, with no counts
    C-->>H: "Couldn't load the wines.", and the rest of the home shows
  end
  Note over C,Q: back to the tab past 30 s, the counts reload
  Note over C,Q: while they reload, the card keeps what it shows, and counts stay if the reload fails
```

- **`ui/ModuleCard`** (shadcn's `Card`, as the design): an icon, the module's name, a line of figures, a bar while they load, and a link in its footer through `asChild`. **`ModuleCardSkeleton`** for the home's skeleton (agreed).
- **`cellar`'s `api/use-wine-counts.ts`**: `wineCountsQuery`, one query making both calls, keyed under the wine list's key so invalidating every wine list catches it; `loadWineCounts` prefetches it; `useWineCounts` reads it with `useQuery` (`retryOnMount` off), answering the counts, a failure, or loading (agreed: an exception to `useSuspenseQuery`, so a failure stays in the card).
- **`CellarCard`**, from `cellar`'s `index.ts`: "Cellar", "12 published, 3 drafts" (plural keys, agreed: "1 published, 1 draft"), "No wines yet." when both are 0, "Couldn't load the wines." on a failure, and "Open Cellar" to Wines.
- **`app/modules.ts`**: `[{ product: "cellar", card: CellarCard, loadCard: loadWineCounts }]` (agreed: only what this task needs). The home route's loader loads each module's card you have; its `pendingComponent` passes how many to `HomeSkeleton`; it passes the modules to `HomePage`, which draws each card whose module you have. `HomeModule`'s type is `account`'s, so `account` still imports no product.
- **Tests**: the home page (the card with Cellar on and `cellar:wines:list`; none without it, or with Cellar off; a failure keeps the rest of the home; axe); `CellarCard` (counts, none, failed, refreshing on coming back to the tab, plurals, Portuguese); `ModuleCard`; `useWineCounts`; end to end, a new account's home shows its card.
- **Docs**: `home.md` (text keys, skeleton), `features.md` (`modules.ts`' shape, `ModuleCardSkeleton`), `data.md` (the home card's exception to `useSuspenseQuery`, and the home's skeleton now shows), `testing.md`'s end-to-end list.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **The home's loader** (`account`'s `api/load-home.ts`, `loadHome`) reads the account through `loadAccount`, not the cache directly. TanStack Router runs a child's loader alongside its parent's, so reading the account directly asked the API for an id that isn't one, which the account route refuses without asking (its test caught it). `loadAccount` refuses it the same way, and a second load of a valid id joins the one already in flight.
- **`useWineCounts`** is one `queryOptions` that makes both calls together, under `[/accounts/{id}/cellar/wines, "counts"]`. A failed query has no data, so it's stale at once: coming back to the tab after a failure reloads it without waiting 30 seconds, and the card shows a bar until the answer arrives (agreed).
- **`ModuleCard`'s name** is a level-2 heading (`CardTitle` with `role="heading"`), under the home's `h1`, so the card has a name screen readers can jump to.
- **Unanswered calls now fail the test (agreed, in this PR).** testing.md already said so, but MSW only failed the call. That went unnoticed until this card, the first page that copes with a failed call. `startApi` records every call nothing answered, and `failOnUnanswered`, after each test, fails the test and names the call. To keep that cheap:
  - `renderRoute` answers each account's home counts as no wines, as it already answers you and your accounts. So the shell, top bar, details and access tests need nothing for the card.
  - What a test answered before `renderRoute` now wins over its defaults (they used to win, since MSW puts the latest handlers first).
  - Strict mode caught 10 older tests (`_signedIn`, sign-in) that opened `/` without answering `GET /accounts`; they now answer it.
  - `AccountSummary`'s test looks for the "Cellar" badge by its slot, since the card's heading says "Cellar" too.
- **`staleTime`** is exported from `platform/api/query-client.ts`, so the refresh test moves the clock past it without writing 30 seconds into the test (only `Date` is faked).
- **Fresh review, fixed (agreed):**
  - While the counts reload after a failure, the card keeps "Couldn't load the wines." rather than swapping to a bar at once. If a reload fails with counts on screen, the counts stay. `useWineCounts` now reads from the data and `errorUpdateCount` rather than TanStack's `status`, which resets to `pending` on a refetch with no data. Both states are in `home.md`'s States table and have tests.
  - Portuguese plurals followed Brazil's rules (`Intl.PluralRules("pt")` makes 0 singular: "0 rascunho", and "0 vinho" on Wines). `startI18n` now points i18next's plural rules at `pt-PT` and `en-GB`, which fixes every key. It does this through `i18next.services.pluralResolver`, which i18next types as `any`, so `platform/i18n`'s test fails if an update changes it. Noted in `language.md`.
  - A count answered without `total` now fails the query, rather than reading as 0.
  - The page test checks only that the card shows; the card's test checks Open Cellar goes to Wines.
  - The hook's test checks that invalidating every wine list reaches the counts, not the client's key format, and each test has its own account.
  - The end-to-end test adds a wine through the API and expects "0 published, 1 draft", so it proves the real counts.
  - `ModuleCard`'s name is a real `h2`.
  - Doc gaps: `features.md` (cellar's exports), and `home.md`'s Calls "When" column and plural keys.
- Checked that the tests catch regressions: a loader that ignores the module fails "shows no card ... asks for no wines", and a card with `refetchOnWindowFocus` off fails both refresh tests.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/33
<!-- SECTION:FINAL_SUMMARY:END -->
