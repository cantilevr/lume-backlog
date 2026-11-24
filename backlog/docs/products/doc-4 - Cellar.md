---
id: doc-4
title: Cellar
type: specification
created_date: '2026-11-20T00:52:00Z'
updated_date: '2026-11-24T02:09:00Z'
---
A wine seller's catalogue, shared online. A seller lists their wines in Backoffice and shares a
link. Buyers browse it, and anything they want to ask goes to the seller on WhatsApp. Cellar takes no
orders. The catalogue is in Portuguese and English.

## Who uses it

```mermaid
usecase-beta
direction LR
actor seller("Seller")
actor trade("Trade buyers")
actor online("People online")
systemBoundary cellar["Cellar"]
  uc1("1 Keep the catalogue")
  uc2("2 Browse the shared link, contact the seller")
  uc3("3 Read the trade price list")
  uc4("4 Import wines")
  uc5("5 Type in stock")
end
seller --> uc1
seller --> uc2
trade --> uc2
online --> uc2
seller --> uc3
trade --> uc3
seller --> uc4
seller --> uc5
```

## Where it's used

| Where | What happens there |
|---|---|
| Cellar's module in Backoffice | The seller keeps the catalogue: wines, formats and prices, photos, tasting notes, technical sheets, import |
| `lume-cellar`, at `cellar.<domain>/<seller>` | Buyers browse the shared catalogue and contact the seller, on phones and desktops |

## What a wine holds

| Field | Required |
|---|---|
| Producer | Yes |
| Name | Yes |
| Region | Yes |
| Grape | Yes |
| Vintage | Yes |
| Alcohol | Yes |
| Price per format | Yes, at least one format. A format is a bottle size or a case. |
| Photo | No; may be fetched online |
| Tasting notes | No |
| Technical sheet | No; a PDF the seller uploads |

## Capabilities

In order of priority. How the order is set is in the README, under "How work is planned".

| # | Capability | Value | Effort | Needs |
|---|---|---|---|---|
| 1 | The seller's catalogue: wines, formats and prices, photos, tasting notes, technical sheets | High | High | Backoffice 1 |
| 2 | The shared link: browse and filter by producer, region and grape, a page per wine, contact on WhatsApp | High | Medium | 1, Backoffice 2 |
| 3 | Trade price list: a list for trade buyers (see Open) | Medium | Low | 1 |
| 4 | Import: an agent turns a spreadsheet, a PDF or photos of labels into draft wines the seller reviews | High | Medium | 1 |
| 5 | Stock, typed in by the seller | Low | Low | 1 |

## Not planned

- Orders.

## Open

- **Trade price list:** a printable or downloadable list for trade buyers.
