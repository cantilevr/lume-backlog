---
id: LUME-346
title: 'The cart: a line''s quantity'
status: Done
assignee: []
created_date: '2026-12-22T19:16:55Z'
updated_date: '2026-12-23T02:03:00Z'
labels:
  - cellar
milestone: m-5
dependencies:
  - LUME-345
type: feature
project: lume-cellar
ordinal: 290000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The buyer changes how many of a line they want, on the cart.

Built from `patterns/cart.md` (Server Actions; `changeQuantity`; each loads the seller again; an action that can't read the API), `pages/cart.md` (the stepper), `patterns/layout.md` (`QuantityStepper` on the cart). Design: `#cart`. Reuses LUME-339's cookie rewrite.

Docs to update: doc-4, "Where it's used": lume-cellar's row: a line's quantity changes on the cart.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A line's quantity changes from 1 to 99, minus stopping at 1, and the total and the header's count follow
- [x] #2 A change to a line another tab removed does nothing, and never adds it back
- [x] #3 A change does nothing for a seller with Cellar off or without WhatsApp, or a quantity outside 1 to 99
- [x] #4 When the API can't be read, nothing changes and the line says "Couldn't update the cart. Try again."
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `cart`'s `change-quantity.ts`, a Server Action, `changeQuantity(address, format, quantity)`: the arguments read as `addToCart` reads them (moved to one module, `arguments.ts`, that both use: the address in its normal form, the wine's UUID lowercased, the size and units whole above 0, the quantity 1 to 99); the seller loaded again, nothing for one the API doesn't answer or without WhatsApp; the cart's wines read with `listWinesByIds`; for a line still offered in the cookie, the cookie written with its new quantity and without the gone lines, through LUME-339's `cookieValueOf` and `cookieOptions`. Otherwise it changes nothing and renders the page again with `refresh()`, as `addToCart` does, so the cart shows the cookie as it is now: a line another tab removed is gone, never added back. It throws when the API can't be read.
- `CartLine` gains `CartQuantity`, a client component in `cart`'s components: a form, its action `changeQuantity`, bound to the address by the cart's route as a wine's Add is, holding `ui`'s `QuantityStepper`, its minus disabled at 1 on the cart (a new prop), and a polite status with `cartFailed` when the action fails, until the next try. Each change to the number, by minus, plus or typed, that is a quantity from 1 to 99 sends it; the number shows at once through React's `useOptimistic`, and goes back to the cart's own when the change fails or does nothing. Setting the cookie renders the page again, so the line's price, the total and the header's count follow.
- `LineItem` gains an `actions` slot under the title and price, as the design's `#cart` places the stepper (and later Remove).
- Messages: `quantity` and `cartFailed` in `cart`'s.
- Tests: the action in `test/features/cart/change-quantity.test.ts`; the component in `test/features/cart/cart-quantity.test.tsx`; the cart's page passes the stepper in `test/app/cart.test.tsx`; end to end in `e2e/cart.spec.ts`, a change to the quantity moves the line's price, the total and the header's count.
- Docs: `patterns/cart.md` (`changeQuantity` refreshing when it changes nothing), `pages/cart.md`, `patterns/layout.md` (`QuantityStepper`, `LineItem`), `patterns/testing.md`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: a `changeQuantity` that changes nothing renders the page again with `refresh()`, as `addToCart` does, so a line another tab removed leaves the page.
- `changeQuantity` checks the line is in the cookie before reading the wines, so a removed line or an empty cart calls only the seller. For a line in the cookie but no longer offered it writes nothing.
- The feature components lint forbids HTML elements, so the cart's form and status are `ui`'s `QuantityForm`, as a wine's Add is `AddForm`.
- Something typed that isn't a quantity (an emptied field, 0, 100) is shown, not sent; leaving the field (the form's `onBlur`) shows the line's own again. The docs didn't say what an emptied field does; this is the smallest behaviour that doesn't leave a blank stepper, and `pages/cart.md` now says it.
- Review: the failure's status is held in `useOptimistic` too, so it empties while the next try is sent and a second failure is heard; it sits under the stepper (`basis-full`); Enter after typing sends nothing again.
- Agreed with the user: a typed quantity is sent on Enter or on leaving the field, not as it's typed; minus and plus send at once (`QuantityStepper`'s `onStep`). They step from, and are disabled by, what's typed when it's a quantity, or else the line's own (`stepFrom`), so a browser that blurs the field before a click and one that doesn't land on the same number.
- Agreed with the user: Send on WhatsApp is disabled while a line's change is on its way to the server, until the page renders again with it (`CartChanges`, a `useOptimistic` every change holds; `WhatsAppButton`'s `disabled`: no `href`, `role="link"`, `aria-disabled`). A tap on Send right after typing blurs the field, which sends the change, and opens nothing; the next tap opens the new order. The message stays server-rendered, as the user confirmed.
- The e2e test matches the header's name exactly: by default "Carrinho, 1" also matches "Carrinho, 12", which raced the reload.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/42
<!-- SECTION:FINAL_SUMMARY:END -->
