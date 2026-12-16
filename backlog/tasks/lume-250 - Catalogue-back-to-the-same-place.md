---
id: LUME-250
title: 'Catalogue: back to the same place'
status: In Progress
assignee: []
created_date: '2026-12-15T00:45:20Z'
updated_date: '2026-12-16T14:35:00Z'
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
- [ ] #1 Back from a wine shows the wines loaded before, scrolled to where the buyer was
- [ ] #2 Any other arrival starts from the first 24
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/catalogue.md` ("Back from a wine") and `docs/patterns/layout.md`.

- **What's kept:** `MoreWines` keeps `{ wines, next, scrollY }` in `sessionStorage` under `lume.catalogue:{address}:{language}:{the filters' query string}`: the wines it appended, the cursor, and where the page was. It saves this **as the buyer leaves**: in a `useLayoutEffect` cleanup when it unmounts (the client-side navigation to a wine; the old page's DOM, and so `scrollY`, is still there), and on `pagehide` for a full navigation away. This replaces the doc's "after each load", agreed with the user, because `scrollY` at the last load isn't where the buyer was.
- **Telling a back from any other arrival:** a small client module in the catalogue feature notes the URL a `popstate` lands on (a back or forward within the app), and, when the document itself loaded through back or forward (`performance`'s navigation entry is `back_forward`), the URL it loaded at. On mount, `MoreWines` restores only if that noted URL is the current one, and uses the note up, so a later push to the same URL (the wine's "All wines", a filter, a link) starts again from the first 24. `router.bfcacheId` doesn't work here: it only survives back and forward with `cacheComponents`, which this app doesn't turn on.
- **Restoring:** in a layout effect on mount, `MoreWines` reads the entry, appends its wines after the page's own 24, sets the cursor to its `next`, and once they're in the DOM scrolls to `scrollY`, all before paint, so there's no flash and no hydration mismatch on a full `back_forward` load. Loading carries on from the restored cursor as the buyer scrolls. Unreadable or malformed storage counts as no entry.
- **Tests:** in `test/features/catalogue/more-wines.test.tsx`, back to the catalogue with an entry renders its wines after the first 24, scrolls to `scrollY` and loads on from `next`; a push arrival, or a back to another address, language or filters, ignores the entry; leaving saves the entry. In `e2e/catalogue.spec.ts`, scroll until the 25th loads, open it, go back: the 25th is there and the page is where it was; then open the catalogue by a link: 24 wines.
- **Docs:** `pages/catalogue.md` ("Back from a wine": saved on leaving, how a back is told), `patterns/testing.md` (the component and end-to-end tests' rows), and `patterns/layout.md` if the new module needs a line.
<!-- SECTION:PLAN:END -->
