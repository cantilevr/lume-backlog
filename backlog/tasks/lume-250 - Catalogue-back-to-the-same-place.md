---
id: LUME-250
title: 'Catalogue: back to the same place'
status: Done
assignee: []
created_date: '2026-12-15T00:45:20Z'
updated_date: '2026-12-16T18:04:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-249
type: feature
project: lume-cellar
ordinal: 208000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 7 of Cellar: Shared catalogue, Filter and scroll.

Built from lume-cellar `pages/catalogue.md` (the place kept in sessionStorage).

This task closes the slice. Check, in production: with 25 or more published wines (typed in Console, or added through the API with a session, as the e2e seed does), the 25th loads on scrolling.

Docs to update: doc-4, "Where it's used": lume-cellar's row.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Back from a wine shows the wines loaded before, scrolled to where the buyer was
- [x] #2 Any other arrival starts from the first 24
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/catalogue.md` ("Back from a wine") and `docs/patterns/layout.md`.

- **What's kept:** `MoreWines` keeps in `sessionStorage`, under `lume.catalogue:{address}:{language}:{the filters' query string}`, one place for each history entry, by the entry's key: `{ wines, next, scrollY }`, the wines it appended, the cursor and where the page was. Places of entries no longer in `navigation.entries()` are dropped whenever the places are written. It saves this **as the buyer leaves**, in a `useLayoutEffect` cleanup when it unmounts (the client-side navigation to a wine; the old page is still in the document, so `scrollY` is the buyer's). This replaces the doc's "after each load", agreed with the user.
- **Telling a back from any other arrival:** the Navigation API's `navigation.currentEntry.key`, which stays the same when the browser goes back or forward to an entry and is new for a push. On mount, `MoreWines` restores only if the kept entry is the current one, and takes the place out of storage, so a reload starts again. In a browser without the Navigation API, nothing is kept.
- **Restoring:** in a layout effect on mount, before the first paint: the kept wines after the page's own 24, the cursor set to the kept `next`, then a scroll to `scrollY` once they're in the DOM. Loading carries on from the restored cursor.
- **Tests:** component tests in `test/features/catalogue/more-wines.test.tsx`; an end-to-end test in `e2e/catalogue.spec.ts`.
- **Docs:** `pages/catalogue.md`, `patterns/testing.md`, `patterns/layout.md` (with the user's choice: `components/` also holds the browser-side helpers its components use, as `place.ts`).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `router.bfcacheId` can't tell a back here: it only stays the same across back and forward with `cacheComponents`, which this app doesn't turn on. A module-level `popstate` flag would have to be cleared once it's read, which fails under React's StrictMode (effects run twice in dev), and if it's never cleared, "All wines" after a back would restore. The history entry's key has neither problem.
- The place isn't also saved on `pagehide`, as the plan first said: a reload fires `pagehide`, and the place it saved would then be restored on reload. A full navigation away and back is left to the browser's back/forward cache.
- A forward to the entry restores too, since it's the same entry.
- From the review: a single place per address, language and filters was overwritten by a later visit with the same filters (catalogue → wine → "Todos os vinhos" → back, back started again), so places are kept per history entry. A back that loads the page afresh shows the first 24, then the place once it hydrates; only a back inside the app restores before the first paint. A place on an entry behind a visit to another site isn't in `navigation.entries()` and is dropped; that back starts again.
- Review: every point settled with the reviewer; none left open.
- StrictMode's second mount: the cleanup between the two mounts saves the restored place again (from a ref, with the `scrollY` not yet scrolled to), so the second mount restores it too. A test covers this.
- The scroll waits until the restored wines are the rendered state (`restoring.current.wines === wines`), so it never runs against the shorter page.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/21
<!-- SECTION:FINAL_SUMMARY:END -->
