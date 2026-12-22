---
id: LUME-338
title: Wines and Shared link name the cart
status: To Do
assignee: []
created_date: '2026-12-22T19:16:31Z'
labels:
  - cellar
  - console
milestone: m-5
dependencies: []
type: feature
project: lume-console
ordinal: 282000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Without a WhatsApp contact, buyers can't send the seller a cart either, so Console's two warnings say so from this milestone.

Built from lume-console `pages/wines.md` (Milestones: Cart, `noWhatsapp`) and `pages/shared-link.md` (`noWhatsappLink`). Designs: `#wines-no-whatsapp`, `#shared-link-no-whatsapp`.

- Drops the keys `noWhatsappContact` and `noWhatsappLinkEarly`.
- In `wines.md`: the Cart row of Milestones goes, and the Shared catalogue row's `noWhatsappContact` becomes `noWhatsapp`.
- In `shared-link.md`: the "Without a WhatsApp contact" bullet quotes the cart wording as `noWhatsappLink`, losing its "from the Cart milestone…" sentence, and the `noWhatsappLinkEarly` key row goes.

Docs to update: doc-4, "Where it's used": "Console's shared link": both warnings name the cart.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Without WhatsApp, Wines says "Buyers can't contact you or send you a cart until you add your WhatsApp." and Shared link "Buyers can browse, but can't contact you or send you a cart until you add your WhatsApp.", in both languages
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
