---
id: doc-28
title: Delivery
type: specification
created_date: '2026-11-21T00:59:00Z'
updated_date: '2026-11-24T02:09:00Z'
---
Orders delivered to guests, through Uber Eats, Glovo and Bolt Food, or by the restaurant's own couriers.

## Who uses it

```mermaid
usecase-beta
direction LR
actor guest("Guests")
actor staff("Staff")
actor courier("Couriers")
actor owner("Owner or manager")
actor uber("Uber Eats")
actor glovo("Glovo")
actor bolt("Bolt Food")
systemBoundary delivery["Delivery"]
  uc1("1 Take Uber Eats orders")
  uc2("2 Invoice every delivery order")
  uc3("3 Pause delivery everywhere")
  uc4("4 Take Glovo orders")
  uc5("5 Set delivery prices or a delivery menu")
  uc6("6 Order the restaurant's own delivery")
  uc7("7 Deliver own orders")
  uc8("8 Pay the courier in cash")
  uc9("9 Undo a pause or a delivery mark")
  uc10("10 Take Bolt Food orders")
  uc11("11 Order own delivery by WhatsApp")
end
guest --> uc1
owner --> uc1
uber --> uc1
staff --> uc3
guest --> uc4
owner --> uc4
glovo --> uc4
owner --> uc5
guest --> uc6
owner --> uc6
courier --> uc7
guest --> uc7
guest --> uc8
courier --> uc8
staff --> uc9
courier --> uc9
guest --> uc10
owner --> uc10
bolt --> uc10
guest --> uc11
uc1 ..> : include uc2
uc4 ..> : include uc2
uc6 ..> : include uc2
uc10 ..> : include uc2
uc11 ..> : include uc2
```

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
