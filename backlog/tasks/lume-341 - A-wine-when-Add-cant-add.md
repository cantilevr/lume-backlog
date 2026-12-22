---
id: LUME-341
title: 'A wine: when Add can''t add'
status: To Do
assignee: []
created_date: '2026-12-22T19:16:40Z'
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
- [ ] #1 Add changes nothing, and shows no "Added", for a wine no longer published, a format not the wine's, a seller with Cellar off or without WhatsApp, a quantity outside 1 to 99, or a new line when 20 still offered are in the cart; the page then shows the wine as it is now
- [ ] #2 When the API can't be read, nothing changes and the format says "Couldn't update the cart. Try again." / "Não foi possível atualizar o carrinho. Tente novamente."
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
