---
id: LUME-352
title: A format shows by its size
status: Done
assignee: []
created_date: '2026-12-22T20:51:38Z'
updated_date: '2026-12-22T23:07:00Z'
labels:
  - cellar
milestone: m-5
dependencies:
  - LUME-336
type: feature
project: lume-cellar
ordinal: 280600
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A format is its size and units, with no label or id (LUME-336). A wine's page names each format by its size alone, and the cart, not built yet, keys its lines by wine, size and units instead of an offer's id, so a seller who changes a format's size drops it from buyers' carts instead of changing it under them.

Built from lume-cellar `pages/wine.md` (A format, `OfferRow`), `patterns/layout.md` (`OfferList`, `OfferItem`) and `patterns/cart.md`; this task changes them to match. No design change.

- Bumps the client to LUME-336's version.
- `patterns/cart.md`: a cookie line becomes `wine.ml.units.quantity`; read strictly, the millilitres and units are whole numbers above zero; a line whose wine no longer has that size and units is gone; "a format changed in place, under the same id, changes the buyer's line" goes; the message names a format by its size, without a label. The cart's tasks (LUME-339 on) build from it.
- `OfferItem` is a format's size and price.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 On a wine's page, each format shows its size and price ("750 ml", "Magnum, 1,5 l", "Case of 6 x 750 ml"), with no label
- [x] #2 Every form on a wine's page names its format by the wine, size and units, with no offer id
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
A format is its size and units, with no label or id (LUME-336); the wine's page and the cart's design follow.

- Bump `@cantilevr/lume-api-client` to 5.0.0, LUME-336's version.
- `wine`'s `Offer` loses `id` and `label`; `getWine` stops mapping them.
- `OfferRow` shows a format's size and price alone (`offerSizeOf`): "750 ml", "1,5 l", "Case of 6 x 750 ml". `OfferItem`'s `label` prop becomes `size`. The offers' React key is the size and units.
- Tests and e2e fixtures lose the offers' labels and ids.
- Docs: `pages/wine.md` (A format, `OfferRow`), `patterns/layout.md` (`OfferList`, `OfferItem`: a format's size and price), `patterns/cart.md` (a cookie line is `wine.ml.units.quantity`, the millilitres and units read strictly as whole numbers above zero; a line whose wine no longer has that size and units is gone; "a format changed in place" goes; the message names a format by its size, without a label).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: 1500 ml shows its size alone, "1,5 l", not "Magnum, 1,5 l"; criterion #1's example stays as written.
- Agreed: criterion #2 is verified by `patterns/cart.md` and by the offers carrying no id; the page has no form until LUME-339 builds Add.
- `patterns/search.md`'s `{size}` lost "without the seller's label", and the preview test's name with it: there is no label to leave out.
- Review: the reviewer found no correctness issue; two doc-wording points (rewrapped long lines, and cart.md's "a format no longer offered (the wine no longer has that size and units)") were fixed. No point left open.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/33
<!-- SECTION:FINAL_SUMMARY:END -->
