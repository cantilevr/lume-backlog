---
id: doc-28
title: Delivery
type: specification
created_date: '2026-11-21T00:59:00Z'
updated_date: '2026-11-21T01:26:00Z'
---
Orders delivered to guests, through Uber Eats, Glovo and Bolt Food, or by the restaurant's own couriers.

## Who uses it

| Who | Uses Delivery to |
|---|---|
| Guests | Order on the platforms, or order the restaurant's own delivery in `lume-guest` or by WhatsApp |
| Staff | Follow delivery orders, pause delivery when the kitchen is full |
| Couriers | Deliver the restaurant's own orders |
| Owner or manager | Connect the platforms, set delivery prices or a delivery menu, set the delivery area and fees |

## Where it's used

| Where | What happens there |
|---|---|
| Delivery's module in Backoffice | Platform connections; delivery prices or menu; the delivery area and fees |
| `lume-pos` | Delivery orders; pausing delivery on every platform at once |
| `lume-guest` | Guests order the restaurant's own delivery |
| WhatsApp | An agent takes delivery orders by chat |
| `lume-staff` | Couriers' deliveries |
| Uber Eats, Glovo, Bolt Food | Orders placed there come into lume |

## Capabilities

- Connected directly to Uber Eats, Glovo and Bolt Food.
- What lume sends them: sections, dishes, options, photos, prices, dish availability and opening hours.
  Delivery can have its own prices, or a separate menu.
- Platform orders accepted automatically and sent straight to the kitchen; their status (preparing,
  ready for pickup) goes back to the platform.
- Delivery paused on every platform at once, from `lume-pos`.
- Own delivery: guests order in `lume-guest`, in Restaurant apps or by WhatsApp. The address is checked against the delivery
  area, a radius from the restaurant with fees by distance, and the guest sees the fee and an estimated
  time.
- Couriers, in `lume-staff`: their deliveries with the address, navigation there, and marking each one
  delivered. The guest gets a message when it is on its way.
- Own delivery paid online when ordering, or in cash to the courier.
- Every delivery order invoiced through Invoicing.
