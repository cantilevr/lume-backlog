---
id: LUME-341
title: 'A wine: when Add can''t add'
status: Done
assignee: []
created_date: '2026-12-22T19:16:40Z'
updated_date: '2026-12-22T23:57:00Z'
labels:
  - cellar
milestone: m-5
dependencies:
  - LUME-340
type: feature
project: lume-cellar
ordinal: 285000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
An Add from a page that's out of date, or one the API can't answer, changes nothing and says so.

Built from `patterns/cart.md` (each action's reads; `addToCart`; an action that can't read the API), `pages/wine.md` (an Add that changes nothing; `cartFailed`).

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Add changes nothing, and shows no "Added", for a wine no longer published, a format not the wine's, a seller with Cellar off or without WhatsApp, a quantity outside 1 to 99, or a new line when 20 still offered are in the cart; the page then shows the wine as it is now
- [x] #2 When the API can't be read, nothing changes and the format says "Couldn't update the cart. Try again." / "Não foi possível atualizar o carrinho. Tente novamente."
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `patterns/cart.md` ("Each action but `emptyCart` reads the cart's wines first", `addToCart`, "When an action can't read the API") and `pages/wine.md` (a format, `cartFailed`).

- **An Add that changes nothing shows the wine as it is now:** `addToCart` already refuses every case in #1 and answers `"unchanged"`. It now also calls `refresh()` from `next/cache` before it answers `"unchanged"`, so the page renders again from the API. An unpublished wine then shows its not-found page, and a gone format is no longer listed. An Add that adds already renders the page again, because it sets the cookie.
- **When the API can't be read:** `getSeller` and `listWinesByIds` throw on a 5xx, a 429 or no answer, before the cookie is written, so nothing changes. The action keeps throwing, so `onRequestError` logs the failure and Sentry has it, as `moreWines` does. `wine`'s `AddToCart` catches the rejected action, whatever the failure (an unknown action id after a deploy too, as `rendering.md` says). It then shows `cartFailed` in the format's status until the next try, which clears it.
- **Text:** `cartFailed` in `wine`'s `en.json` and `pt.json`, passed to `AddToCart` in its `words`.
- **Tests:**
  - `test/features/cart/add-to-cart.test.ts`: each unchanged case refreshes the page, an Add that adds doesn't, and a 5xx from the seller or the wines throws with no cookie written.
  - `test/features/wine/add-to-cart.test.tsx`: a rejected Add shows `cartFailed` and no "Added", and the next try clears it.
  - `e2e/wine.spec.ts`: Add on a wine unpublished since the page loaded shows "This wine is no longer in the catalogue." and writes no cookie.
- **Docs:** `cart.md` says how the page shows the wine as it is now (`refresh()`). `testing.md`'s rows list the new tests.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `refresh()` is called for every `"unchanged"` answer, even for arguments refused before any call. That costs one render of the page, and keeps a single rule.
- `AddToCart` catches any rejection of its action. That covers a 5xx or no answer from the API, which the action throws (so `onRequestError` logs it), and also a request the server never answered, or an action id an older page posts after a deploy (`rendering.md`).
- The end-to-end runs here went against an API already on port 8080 (another lume stack's e2e API), since `lume-cellar-e2e`'s own couldn't bind it. CI runs its own.
- Checked that the new end-to-end test fails without `refresh()`: the not-found page doesn't show.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/36
<!-- SECTION:FINAL_SUMMARY:END -->
