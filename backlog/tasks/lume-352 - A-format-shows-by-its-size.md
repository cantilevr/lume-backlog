---
id: LUME-352
title: A format shows by its size
status: To Do
assignee: []
created_date: '2026-12-22T20:51:38Z'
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
- [ ] #1 On a wine's page, each format shows its size and price ("750 ml", "Magnum, 1,5 l", "Case of 6 x 750 ml"), with no label
- [ ] #2 Every form on a wine's page names its format by the wine, size and units, with no offer id
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
