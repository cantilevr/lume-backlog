---
id: doc-29
title: Stock
type: specification
created_date: '2026-11-21T01:08:00Z'
updated_date: '2026-11-24T19:05:00Z'
---
What the restaurant holds, drawn down by what it sells and topped up from its suppliers.

## Who uses it

```mermaid
usecase-beta
direction LR
actor owner("Owner or manager")
actor staff("Staff")
actor supplier("Suppliers")
systemBoundary stock["Stock"]
  uc1("1 Set up items, recipes and suppliers")
  uc2("2 Draw stock down from sales")
  uc3("3 Receive deliveries")
  uc4("4 Count stock")
  uc5("5 Turn a dish off when an ingredient runs out")
  uc6("6 Get a low-stock alert")
  uc7("7 Record waste")
  uc8("8 Fill in a delivery from the supplier's invoice")
  uc9("9 Order from suppliers")
  uc10("10 Undo a delivery, count or waste record")
  uc11("11 Get suggested quantities")
  uc12("12 Set how options change a recipe")
end
owner --> uc1
staff --> uc3
staff --> uc4
owner --> uc6
staff --> uc7
staff --> uc8
owner --> uc9
supplier --> uc9
staff --> uc10
owner --> uc11
owner --> uc12
uc8 ..> : extend uc3
uc11 ..> : extend uc9
```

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
| 6 | A low-stock alert at a level set per item, with a default | Medium | Low | 2, Backoffice 10 |
| 7 | Waste and breakage recorded | Medium | Low | 1 |
| 8 | Deliveries filled in by an agent that reads a photo or PDF of the supplier's invoice, prices included, for review | Medium | Medium | 3 |
| 9 | Orders to suppliers, sent by email or WhatsApp | Medium | Medium | 1 |
| 10 | Undo: the last delivery received, count or waste record undone, in `lume-staff` | Low | Low | 3 |
| 11 | Suggested quantities on orders to suppliers, which the user can change | Low | Medium | 9 |
| 12 | How a dish's options change its recipe | Low | Medium | 1, Menu 6 |

## Not planned

Dish costs and margins; they belong to Analytics.
