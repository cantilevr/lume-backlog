---
id: doc-24
title: Kitchen
type: specification
created_date: '2026-11-20T21:51:00Z'
updated_date: '2026-11-24T00:09:00Z'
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
| `lume-pos` | An alert when an order is ready |

## Capabilities

In order of priority. How the order is set is in the README, under "How work is planned".

| # | Capability | Value | Effort | Needs |
|---|---|---|---|---|
| 1 | A station screen in `lume-kitchen`, showing its orders in arrival order: the table or "takeaway", the lines with their options and notes, and the time since the order arrived. One station by default, which gets everything | High | Medium | Orders 1 |
| 2 | Each order moves from new, to in preparation, to ready | High | Low | 1 |
| 3 | Several stations, with each dish sent to one | High | Medium | 1 |
| 4 | Printed tickets | High | Medium | Orders 1 |
| 5 | An alert at `lume-pos` when an order is ready | Medium | Low | 2 |
| 6 | The waiter hears in `lume-staff` when an order is ready | Medium | Low | 2, Team 1 |
| 7 | Undo: an order's last move undone, in `lume-kitchen` | Low | Low | 2 |

A takeaway guest gets a message when their order is ready (Orders 8).

## Not planned

Preparation times.
