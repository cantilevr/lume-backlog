---
id: LUME-190
title: 'A wine: the Remove dialog waits until Wines has loaded'
status: Done
assignee: []
created_date: '2026-12-11T16:56:59Z'
updated_date: '2026-12-13T17:29:00Z'
labels:
  - cellar
dependencies: []
type: bug
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
LUME-148 meant the Remove dialog on a wine's page to stay open, with its spinner, until Wines opens (lume-console `docs/pages/wine.md`, "Removing, waiting"). It doesn't when Wines' list isn't cached, as when the wine was opened from its own address.

`useRemoveWine`'s `onDone` (`src/features/cellar/api/use-remove-wine.ts`) awaits `reloadWineLists`, which only refetches lists already in the cache, then calls `router.navigate` to Wines. With nothing cached, the navigation starts at once and Wines' loader fetches the list; after the router's `pendingMs` (300 ms), Wines' pending state replaces the wine page, and the dialog with it. The dialog's spinner shows on the same 300 ms timer, so the page test "holds the dialog open, with a spinner, until the removal and the reloaded lists answer" (`test/features/cellar/pages/wine-page.test.tsx`) races it: it fails about 1 run in 20.

Decided with the user (2026-12-13): the dialog waits until Wines has loaded, as `wine.md` says, rather than only until the removal answers. Running Wines' loader before navigating (`router.preloadRoute`) is one way. The test then holds the list's request past the router's pending delay instead of racing it.

Found during LUME-150 (2026-12-11).

Built from: lume-console `src/features/cellar/api/use-remove-wine.ts`, `docs/pages/wine.md` (Removing, waiting), `test/features/cellar/pages/wine-page.test.tsx`

Integration branch: bug/wine-page-fixes
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 When a wine opened from its own address is removed, the Remove dialog stays open with its spinner until Wines has loaded its list, however long that takes, and Wines then shows without the wine
- [x] #2 The page test of the dialog waiting passes every time, including with a pause longer than the router's pending delay before its checks
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `useRemoveWine`'s `onDone` (`src/features/cellar/api/use-remove-wine.ts`): after `reloadWineLists`, run Wines' loader with `router.preloadRoute` (same `to`, `params` and empty `search` as the navigation), and only then `router.navigate`. The dialog's action stays pending through the preload, so the dialog keeps its spinner until Wines' list has loaded, cached or not; the navigation then finds the list fresh and Wines shows without its skeleton.
- `test/features/cellar/pages/wine-page.test.tsx`, "holds the dialog open, with a spinner, …": once the spinner shows, wait past the router's pending delay (`pendingMs`) with the list still held, then check the dialog is still open with its spinner; release the list and Wines shows.
- `docs/pages/wine.md` (Remove): say `useRemoveWine` loads Wines' list before going to it, so the dialog waits for it.

Page doc: `docs/pages/wine.md`, "Removing, waiting" (https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#wine-removing).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Entering Wines after the preload runs its loader again (`shouldReload` on "enter"), but `loadWines`' `ensureInfiniteQueryData` returns the list just loaded, with no second request.
- If Wines' list fails, `preloadRoute` doesn't throw; entering Wines asks for it once more before Wines shows its error, the dialog waiting through both. Kept, with the user's agreement; `wine.md` says so.
- Found in review, fixed here at the user's request: while the dialog waited, coming back to the tab refetched the wine, which 404s once removed, so the page became "This wine was removed." under the dialog. `stopReloadingWine` (`use-wine.ts`), called first in `onDone`, marks the cached wine query so `refetchOnWindowFocus` and `refetchOnReconnect` skip it, and cancels a fetch in flight. The mark goes with the query when `removeQueries` drops it. `data.md`'s "You come back to the tab" row names the exception.
- The dialog test pauses `pendingMs` before checking Wines' skeleton never came; the user agreed `testing.md` names this as the one exception to "never after a fixed sleep".
- Without the fix, the dialog test fails every time; with it, it passed 20 runs in a row.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/56
<!-- SECTION:FINAL_SUMMARY:END -->
