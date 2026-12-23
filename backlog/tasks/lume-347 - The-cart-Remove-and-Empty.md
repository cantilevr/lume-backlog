---
id: LUME-347
title: 'The cart: Remove and Empty'
status: Done
assignee: []
created_date: '2026-12-22T19:16:58Z'
updated_date: '2026-12-23T02:28:00Z'
labels:
  - cellar
milestone: m-5
dependencies:
  - LUME-346
type: feature
project: lume-cellar
ordinal: 291000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The buyer takes a line away, or starts again.

Built from `patterns/cart.md` (`removeLine`; `emptyCart`, which calls nothing), `pages/cart.md` (Remove, "Empty the cart"). Design: `#cart`.

Docs to update: doc-4, "Where it's used": lume-cellar's row: Remove and "Empty the cart".
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Remove takes a line away, and the total and the header's count follow; removing a line another tab removed does nothing
- [x] #2 Remove does nothing for a seller with Cellar off or without WhatsApp, and when the API can't be read the line says "Couldn't update the cart. Try again."
- [x] #3 "Empty the cart" empties that seller's cart without asking, calling nothing
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `cart`'s `remove-line.ts`, a Server Action, `removeLine(address, format)`: the address and the format read as the other actions read them (`arguments.ts`, a format's check apart from a line's quantity); the seller loaded again, nothing for one the API doesn't answer or without WhatsApp; for a line in the cookie, the cart's wines read with `listWinesByIds` and the cookie written without the line and without the gone lines. For a line no longer in the cookie it does nothing, calling no wines. Whenever it does nothing it renders the page again with `refresh()`, as `changeQuantity` does. It throws when the API can't be read.
- `cart`'s `empty-cart.ts`, a Server Action, `emptyCart(address)`: calls nothing; for an address in its normal form, deletes that seller's `lume_cart` on its own path, which renders the page again.
- `CartLine` gains Remove beside its stepper, and the summary "Empty the cart" under Send, each a client component in `cart`'s components (`CartRemove`, `CartEmpty`), its action bound to the address by the cart's route. Each is a form of one ghost button, as the design's `#cart` has them (Remove with lucide's `Trash2`, Empty the box's width), disabled while sent, with its own polite status: `cartFailed` when its action fails, until the next try, empty while it's sent. Both hold `CartChanges`, so Send is disabled while they're sent. The line stays until the page renders again without it.
- `ui`: `ButtonForm`, a form of one ghost button and its status, for Remove and Empty, as `AddForm` is for Add. The failure handling `CartQuantity` has (failed, emptied while sent, `startChange`) is shared with them, as `useCartChange`.
- Messages: `remove` and `empty` in `cart`'s.
- Tests: the actions in `test/features/cart/remove-line.test.ts` and `empty-cart.test.ts`; the components in `test/features/cart/`; the page's Remove and Empty in `test/app/cart.test.tsx`; end to end in `e2e/cart.spec.ts`: Remove takes a line away, the total and the header's count following; Empty empties the cart.
- Docs: `patterns/cart.md`, `pages/cart.md`, `patterns/layout.md`, `patterns/testing.md`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: a `removeLine` that changes nothing renders the page again with `refresh()`, as `changeQuantity` does, so a line another tab removed leaves the page.
- Agreed with the user: each control has its own status. Remove says `cartFailed` under itself, apart from the stepper's; Empty says it under its button when its request fails (a server that never answered).
- Agreed with the user: while Remove is sent the line stays, Remove disabled, until the page renders again without it.
- `arguments.ts` reads a format apart from a line's quantity (`formatAsked`), which `removeLine` uses and `lineAsked` builds on.
- `removeLine` takes away a line no longer offered like any other: the cookie is written without the gone lines either way.
- `emptyCart` deletes the cookie with its path and flags (`cookies().delete({ name, path, ... })`); an address that isn't one in its normal form deletes nothing, as it goes into `Set-Cookie`'s path.
- Review: on a phone, a failure's status widened its control's column and Remove wrapped under the stepper. `QuantityForm` and a small `ButtonForm` are now `display: contents`, each status `order-last basis-full`: a row of its own under the line's controls, which never move. Checked in screenshots at 375px: a failed Remove, a failed stepper and Remove together, and a failed Empty.
- Review: "a line's change" became "a change to the cart" in the docs and comments, as Empty disables Send too; comments that described a function or component dropped, per `conventions.md`.
- The e2e tests run against the built app (`pnpm build` first): `pnpm start` serves the last build.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/43
<!-- SECTION:FINAL_SUMMARY:END -->
