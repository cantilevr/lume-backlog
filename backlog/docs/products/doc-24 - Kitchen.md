---
id: doc-24
title: Kitchen
type: specification
created_date: '2026-11-20T21:51:00Z'
updated_date: '2026-11-20T22:07:00Z'
---
What the kitchen makes next. Orders arrive on screens in the kitchen, split by station, and the kitchen
marks each one as it goes.

## Who uses it

| Who | Uses Kitchen to |
|---|---|
| Cooks and bar staff | See what to make, mark progress |
| Owner or manager | Set up stations |

## Where it's used

| Where | What happens there |
|---|---|
| Kitchen's module in Backoffice | Stations, and which dishes go to each |
| `lume-kitchen` | Each station's screen |
| `lume-staff` | The waiter hears when an order is ready |
| `lume-pos` | A sound when an order is ready |

## Capabilities

- Stations: one by default, which gets everything. The restaurant can add stations and send each dish to
  one.
- Each station's screen shows its orders in arrival order: the table or "takeaway", the lines with their
  options and notes, and the time since the order arrived.
- Each order moves from new, to in preparation, to ready.
- When an order is ready, the waiter hears in `lume-staff`, `lume-pos` plays a sound, and a takeaway
  guest gets a message (Orders).
- Printed tickets, supported later, together with keeping the restaurant running when the internet is
  down.

## Not planned

Preparation times.
