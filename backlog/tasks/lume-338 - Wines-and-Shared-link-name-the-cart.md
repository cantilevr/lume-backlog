---
id: LUME-338
title: Wines and Shared link name the cart
status: Done
assignee: []
created_date: '2026-12-22T19:16:31Z'
updated_date: '2026-12-22T19:48:00Z'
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
- [x] #1 Without WhatsApp, Wines says "Buyers can't contact you or send you a cart until you add your WhatsApp." and Shared link "Buyers can browse, but can't contact you or send you a cart until you add your WhatsApp.", in both languages
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `cellar` messages (en, pt): replace `noWhatsappContact` with `noWhatsapp` and `noWhatsappLinkEarly` with `noWhatsappLink`, with the cart wording from `pages/wines.md` and `pages/shared-link.md`.
- `WinesPage` and `CellarLinkLine` use the new keys.
- Tests: the Wines page's and `CellarLinkLine`'s No WhatsApp tests expect the new sentences; Wines gains a Portuguese check, as `CellarLinkLine` has, so both pages are checked in both languages.
- Docs: `wines.md` loses the Cart milestone row and its Shared catalogue row names `noWhatsapp`, and the `noWhatsappContact` key row goes; `shared-link.md`'s "Without a WhatsApp contact" bullet quotes the cart wording as `noWhatsappLink`, and the `noWhatsappLinkEarly` row goes.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `cellar/cart` didn't exist yet; it was created from `main` and pushed.
- Wines had no Portuguese check of its No WhatsApp notice; one is added with the page's other Portuguese tests, so the criterion's "in both languages" is tested on both pages.
- Review: no findings left. The empty commit opening the draft stays, since the pull request is squashed and the workflow forbids force-pushes.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/87
<!-- SECTION:FINAL_SUMMARY:END -->
