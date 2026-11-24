---
id: doc-29
title: Stock
type: specification
created_date: '2026-11-21T01:08:00Z'
updated_date: '2026-11-24T00:09:00Z'
---
What the restaurant holds, drawn down by what it sells and topped up from its suppliers.

## Who uses it

| Who | Uses Stock to |
|---|---|
| Owner or manager | Set up items, recipes and suppliers; order from suppliers |
| Staff | Receive deliveries, record waste, count stock |

## Where it's used

| Where | What happens there |
|---|---|
| Stock's module in Backoffice | Items, recipes, suppliers, alert levels, orders to suppliers |
| `lume-staff` | Receiving deliveries, recording waste, stocktakes, on a phone in the storeroom |

## What stock holds

- **Item:** an ingredient with its unit (kg, litres, units), a product sold as it is (a bottled drink),
  or, optionally, a dish itself.
- **Recipe:** a dish's ingredients and their quantities, and how its options change them ("extra
  cheese" uses 30 g more), for the dishes the restaurant chooses to track.
- **Supplier:** who the restaurant buys from, and how to reach them.

## Capabilities

In order of priority. How the order is set is in the README, under "How work is planned".

| # | Capability | Value | Effort | Needs |
|---|---|---|---|---|
| 1 | Items, recipes for the dishes the restaurant tracks, and suppliers | High | Medium | Backoffice 1 |
| 2 | Sales draw stock down, through the recipes of tracked dishes | High | Medium | 1, Orders 1 |
| 3 | Deliveries received by hand in `lume-staff`, with the prices paid | High | Medium | 1, Team 1 |
| 4 | Stocktakes in `lume-staff`, which correct lume's numbers to what is on the shelves | High | Medium | 1, Team 1 |
| 5 | A dish turned off automatically when an ingredient runs out | Medium | Low | 2, Menu 4 |
| 6 | A low-stock alert at a level set per item, with a default | Medium | Low | 2, Backoffice 8 |
| 7 | Waste and breakage recorded | Medium | Low | 1 |
| 8 | Deliveries filled in by an agent that reads a photo or PDF of the supplier's invoice, prices included, for review | Medium | Medium | 3 |
| 9 | Orders to suppliers, sent by email or WhatsApp | Medium | Medium | 1 |
| 10 | Undo: the last delivery received, count or waste record undone, in `lume-staff` | Low | Low | 3 |
| 11 | Suggested quantities on orders to suppliers, which the user can change | Low | Medium | 9 |
| 12 | How a dish's options change its recipe | Low | Medium | 1, Menu 6 |

## Not planned

Dish costs and margins; they belong to Analytics.
