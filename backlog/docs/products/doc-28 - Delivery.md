---
id: doc-28
title: Delivery
type: specification
created_date: '2026-11-21T00:59:00Z'
updated_date: '2026-11-24T00:09:00Z'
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

In order of priority. How the order is set is in the README, under "How work is planned".

| # | Capability | Value | Effort | Needs |
|---|---|---|---|---|
| 1 | Uber Eats, connected directly: lume sends sections, dishes, options, photos, prices, dish availability and opening hours; orders placed there are accepted automatically and sent straight to the kitchen, and their status (preparing, ready for pickup) goes back | High | High | Menu 6, Orders 2 |
| 2 | Every delivery order invoiced through Invoicing | High | Low | 1, Invoicing 1 |
| 3 | Delivery paused on every platform at once, from `lume-pos` | Medium | Low | 1 |
| 4 | Glovo, connected the same way | High | High | 1 |
| 5 | Delivery prices of its own, or a separate delivery menu | Medium | Medium | 1 |
| 6 | Own delivery: guests order in `lume-guest`. The address is checked against the delivery area, a radius from the restaurant with fees by distance, and the guest sees the fee and an estimated time and pays online | Medium | High | Payments 8 |
| 7 | Couriers, in `lume-staff`: their deliveries with the address, navigation there, and marking each one delivered. The guest gets a message when it is on its way | Medium | Medium | 6, Team 1 |
| 8 | Own delivery paid in cash to the courier | Low | Low | 7 |
| 9 | Undo: the last pause, or the last delivery marked, undone, in `lume-pos` and `lume-staff` | Low | Low | 3 |
| 10 | Bolt Food, connected the same way | Medium | High | 1 |
| 11 | Own delivery ordered by WhatsApp, through an agent | Medium | High | 6, Reservations 7 |

Items 1, 4 and 10 each need the platform to approve lume as a partner first. Own delivery in Restaurant apps is Restaurant apps' (Restaurant apps 9).
