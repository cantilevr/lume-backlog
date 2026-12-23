---
id: LUME-350
title: The catalogue needs JavaScript
status: Done
assignee: []
created_date: '2026-12-22T19:17:07Z'
updated_date: '2026-12-23T03:04:00Z'
labels:
  - cellar
milestone: m-5
dependencies:
  - LUME-349
  - LUME-336
  - LUME-337
  - LUME-338
type: feature
project: lume-cellar
ordinal: 294000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
lume-cellar no longer supports browsers without JavaScript; search engines reach every wine through the seller's sitemap.

Built from `pages/catalogue.md`, `patterns/search.md`, `patterns/layout.md` (`FilterBar`, `LoadMore`), `patterns/rendering.md`, `patterns/testing.md`.

- Removes: the filters' Apply; `MoreWines`' link; the later pages at `?after=`, with their `noindex, follow`, the refused cursor's 307, `cataloguePath`'s `after`, `afterFrom`, `withoutAfter`, the page's handling of `listWines`' "cursor refused" (the result stays: `moreWines` still throws on it), and `generateMetadata`'s `later` robots; the `apply` and `moreWines` keys; and the `without JavaScript` block in `e2e/catalogue.spec.ts` (`e2e/not-found.spec.ts`'s stays).
- Its "a cursor the API refuses redirects" end-to-end test becomes "`?after=` is ignored, showing the first 24".
- `LoadMore` takes the cursor (`next`) in place of its `more` prop, re-observing for each one and stopping at `null`; `MoreWines`' tests for each page appended and the end reached stay.
- lume-cellar's `docs/README.md`, the Milestones section's first paragraph: deletes what's left of it (the designs paragraph stays).

This task closes the milestone. Once all of its tasks are merged, it lands with `deliver` off; this check is then done in production, and it lands again, marking Cart Delivered. On your own account, with 20 test wines published whose names are long enough that a full cart's link is about 8 KB, so the account has more than 24 (unpublished afterwards):
- `?ids=` answers a published wine; Claude shows `cellar_change_wine`'s new description.
- On a phone: add two formats, open the cart from the header, change a quantity, remove a line, send; on an English page of a two-language seller the message is in Portuguese; empty the cart.
- Fill the cart with the 20 test wines: another format's Add is disabled with "Your cart is full…"; measure the link and send it: the message opens whole on iOS, Android and WhatsApp Web. If any cuts it, a bug task, its fix your call. `patterns/cart.md`'s "the Cart milestone checks a link of about 8 KB" is then rewritten as the result (LUME-0).
- With JavaScript off, the catalogue has no Apply and no "More wines", and `/{address}?after=x` shows the first 24; with it on, scrolling loads every wine.
- Unpublish a few test wines: "Some wines are no longer available…" shows above the lines, and goes after the next change; unpublish the rest: the notice shows above the empty state.
- For a wine whose English name differs from its Portuguese, "Ask on WhatsApp" names it in Portuguese from an English page.
- The privacy policy lists `lume_cart`; Console's Wines and Shared link name the cart for an account without WhatsApp (a second account, or yours with WhatsApp removed for a moment).

Docs to update: doc-4, "Where it's used": lume-cellar's row loses "without JavaScript 'Apply' does" and "without JavaScript, 'More wines' opens the next 24".
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 With JavaScript off, a catalogue has no Apply and no "More wines" link
- [x] #2 A catalogue has no later pages: `?after=` is ignored, showing the first 24
- [x] #3 Scrolling still loads the catalogue's wines 24 at a time, to the last
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `pages/catalogue.md`, `patterns/search.md`, `patterns/layout.md` (`FilterBar`, `LoadMore`), `patterns/rendering.md` and `patterns/testing.md`, which already describe the catalogue without its no-JavaScript fallback:

- `FilterBar` loses its `apply` prop and `<noscript>` Apply; `WineFilters` stops passing it.
- `LoadMore` takes the cursor, `next`, in place of `more`: its observer is re-made for each cursor and stops at `null`; the `<noscript>` "More wines" link goes. `MoreWines` passes its cursor and drops `moreWines` from its words.
- The page: no `afterFrom`, no refused cursor's 307, no redirect for an empty later page, no `later` robots in `generateMetadata`; it always reads the first 24. `listWines` keeps its "cursor refused" result for `moreWines`, which still throws on it.
- `model/address.ts`: `afterFrom` and `withoutAfter` go, and so does `cataloguePath`, whose only caller was the "More wines" link.
- Messages: the `apply` and `moreWines` keys go, in both languages.
- Tests: the page's `?after=` tests become "`?after=` is ignored, showing the first 24", the `noindex, follow` one goes; `address.test.ts` loses the removed functions; `LoadMore`/`MoreWines` tests keep each page appended and the end reached. In `e2e/catalogue.spec.ts`, the `without JavaScript` block goes, and "a cursor the API refuses redirects" becomes "`?after=` is ignored, showing the first 24".
- `docs/README.md`: the Milestones section's first paragraph goes; the designs paragraph stays. Any doc still naming Apply, "More wines" or later pages is brought in line.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `cataloguePath` is deleted, not only its `after`: its one caller was the "More wines" link, so it'd be dead code. `test/features/catalogue/address.test.ts`, which tested only it and `withoutAfter`, goes with it.
- `listWines` has two overloads: without a cursor it answers `WinePage | undefined`, with one `WinePage | "cursor refused" | undefined`. So the page, which never sends one, has no "cursor refused" to handle, and `moreWines` still throws on it.
- The docs (`pages/catalogue.md`, `patterns/*`) already described the catalogue without its no-JavaScript fallback; only `docs/README.md`'s Milestones paragraph changed.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/46
<!-- SECTION:FINAL_SUMMARY:END -->
