---
id: LUME-339
title: 'A wine: Add'
status: Done
assignee: []
created_date: '2026-12-22T19:16:34Z'
updated_date: '2026-12-22T23:35:00Z'
labels:
  - cellar
milestone: m-5
dependencies:
  - LUME-335
  - LUME-352
type: feature
project: lume-cellar
ordinal: 283000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A buyer puts a wine, in one of its formats, into the seller's cart.

Built from `patterns/cart.md` (the cookie; Server Actions; each action's reads; `addToCart`), `pages/wine.md`, `patterns/layout.md` (`QuantityStepper`, `features/cart`). Designs: `#shop-wine`, `#shop-wine-added`, `#shop-wine-no-whatsapp`.

- Bumps the client to the version with "cellar: a seller's wines by id" (LUME-335).
- Builds the cookie's model and its rewrite without gone lines, which every later cart action reuses.
- lume-cellar's `docs/README.md`, the Milestones section's first paragraph: drops "a wine's page shows its formats with their prices and no Add".
- doc-4's lume-cellar row has never had the wine's page (LUME-241's update didn't land), so this task's update adds it too.

Docs to update: doc-4, "Where it's used": lume-cellar's row gains a wine's page (its facts, formats and prices, the technical sheet, "Ask on WhatsApp") and Add, with a quantity from 1 to 99.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 On a wine's page of a seller with WhatsApp, each format has a quantity from 1 to 99 and Add; Add puts that many in the seller's cart, says "Added", and the quantity stays; a seller without WhatsApp has neither
- [x] #2 Adding a format already in the cart adds to it, up to 99, and the line keeps its place; the cart lasts 30 days from its last change, for that seller's pages only
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `patterns/cart.md`, `pages/wine.md`, `patterns/layout.md` and the designs `#shop-wine`, `#shop-wine-added` and `#shop-wine-no-whatsapp`.

- **Client:** 5.0.0, which LUME-352 installed, already has `?ids=` and `cellar.ids.too_many`, so there's nothing to bump.
- **`features/cart/`**, a new feature:
  - `model/cart.ts`: a line (wine id, millilitres, units, quantity); writing the cookie's value (the id as its 16 bytes in base64url, `wine.ml.units.quantity` joined by `~`) and reading back one it wrote (LUME-340 makes reading strict); `withoutGone(lines, wines)`, which drops a line whose wine isn't answered or no longer has that size and units; `added(lines, line)`, which adds to the same format's quantity up to 99 and keeps its place, or appends a new line, at most 20.
  - `api/list-wines-by-ids.ts`: `GET /cellar/sellers/{address}/wines?ids=…&limit=50`, mapped to the cart's own model. For now that's each wine's id and its formats; the cart's page will extend it.
  - `add-to-cart.ts`, the Server Action `addToCart(address, wineId, volumeMl, units, quantity)`. It reads its arguments as a page reads its address. It loads the seller again with `getSeller`, then reads the cart's wines and the new one in one `?ids=` call. It writes `lume_cart` without the gone lines and with the new one, using `Path=/{address}`, a Max-Age of 30 days, `HttpOnly`, `Secure` and `SameSite=Lax`, and answers `"added"`. In each of these cases it changes nothing and answers `"unchanged"`: no seller or no WhatsApp, the wine not published, a format not the wine's, a quantity outside 1–99, or a new line when 20 are still offered. These are the guards agreed for this task; LUME-341 adds what the page then shows, and `cartFailed`.
  - `index.ts` exports `addToCart`, and its `messages/` holds nothing yet.
- **`ui/`:** `QuantityStepper`, a Client Component, from the design: a native number input, `name="quantity"`, 1 to 99, required, with minus and plus buttons (plus disabled at 99). `OfferItem` takes an action under or beside the size and price, as the design lays it out.
- **`features/wine/`:** `AddToCart`, a Client Component: a form whose action is the `addToCart` it's given, through `useActionState`, made of the stepper, Add and a polite `status` region, which says "Added" for 3 seconds after an Add that added. The stepper is controlled, so it keeps its quantity. `WinePage` and `OfferRow` take `addToCart` as a prop, which is absent for a seller without WhatsApp. The route passes it, bound to the address, as the catalogue's route passes `moreWines`, since `cart` imports `wine` and not the other way round. New words: `quantity`, `add`, `added`, plus the stepper's `decrease`/`increase` on every page.
- **Docs:** `README.md`'s Milestones paragraph drops "a wine's page shows its formats with their prices and no Add". `pages/wine.md` says "Added" lasts 3 seconds and how `addToCart` reaches the page. `layout.md` covers `OfferItem`'s action and `QuantityStepper`'s minus.
- **Tests:** the cart model (Vitest); `addToCart` with MSW and `next/headers`'s `cookies` mocked; `AddToCart` with its action given by the test; the wine page with and without WhatsApp; end to end, Add on a seeded wine sets the cookie, says "Added" and keeps the quantity, and a second Add adds to the line.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: addToCart's guards (no seller or WhatsApp, unpublished wine, a format not the wine's, a quantity outside 1–99, a 21st line) are built and tested here, so the cookie only ever gets lines LUME-340's strict reader accepts. LUME-341 adds the page's answer to them.
- Agreed with the user: "Added" shows for 3 seconds after an Add that added.
- Agreed with the user: an Add to a line already at 99 changes nothing, shows no "Added", and doesn't rewrite the cookie (`cart.md`, `wine.md`).
- "Added" lasts 3 seconds, and the status is empty while an Add is pending (through `useFormStatus` in `AddForm`). So each Add that adds is new text in the status and is announced again, and an unchanged Add ends with none.
- The client was already at 5.0.0, with `?ids=`, from LUME-352: there was nothing to bump.
- `AddToCart` gets its words as props from `OfferRow`, as `MoreWines` does. The root layout's `NextIntlClientProvider` carries only the error page's words, so a Client Component calling `useTranslations("wine")` fails with `MISSING_MESSAGE`. The e2e test caught this.
- The status region is `empty:sr-only`, not `empty:hidden`: hidden, it would leave the accessibility tree while empty, and a screen reader could miss "Added".
- `AddForm` is a new `ui/` component (a form with a stepper, Add and a status), since a feature's components have no HTML. `OfferItem` takes an `action`.
- The stepper's words, `decrease` and `increase`, are in `shop`'s messages, with the other words on every page. `quantity`, `add` and `added` are in `wine`'s.
- `addToCart` takes the format as `{ wineId, volumeMl, units }` and the quantity. A wine id in uppercase is lowercased, as the API answers it. An address must already be in its normal form.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/34
<!-- SECTION:FINAL_SUMMARY:END -->
