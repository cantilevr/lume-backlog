---
id: doc-29
title: Stock
type: specification
created_date: '2026-11-21T01:08:00Z'
updated_date: '2026-11-21T01:20:00Z'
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

- Sales draw stock down, through the recipes of tracked dishes.
- Deliveries received by hand, or by an agent that reads a photo or PDF of the supplier's invoice and
  fills it in for review.
- Waste and breakage recorded.
- Stocktakes, which correct lume's numbers to what is on the shelves.
- A dish turned off automatically when an ingredient runs out (Menu).
- A low-stock alert at a level set per item, with a default.
- Orders to suppliers, sent by email or WhatsApp, filled in with suggested quantities the user can change.

## Not planned

Dish costs and margins; they belong to Analytics.
