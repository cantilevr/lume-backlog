---
id: doc-4
title: Cellar
type: specification
created_date: '2026-11-20T00:52:00Z'
updated_date: '2026-11-20T14:12:00Z'
---
A wine seller's catalogue, shared online. A seller lists their wines in Backoffice and shares a
link. Buyers browse it, and anything they want to ask goes to the seller on WhatsApp. Cellar takes no
orders. The catalogue is in Portuguese.

## Who uses it

| Who | Uses Cellar to |
|---|---|
| Seller (first partner: a distributor) | Keep the catalogue and share it with clients |
| Trade buyers (restaurants, mostly) | Browse the wines and contact the seller |
| People online | Browse the wines and contact the seller |

Everyone gets the same link. Prices show both with and without VAT.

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

| Capability | Arrives in |
|---|---|
| The seller's catalogue: wines, formats and prices, photos, tasting notes, technical sheets | Catalogue |
| The shared link: browse and filter, a page per wine, contact on WhatsApp | Shared catalogue |
| Import from a spreadsheet, a PDF or photos of labels | Import |
| Stock, typed in by the seller | Later |

## Deliverables

| # | Deliverable | Contents | Status |
|---|---|---|---|
| 1 | Foundation | Deployed; sign-in for sellers you invite; the first version of Backoffice, holding the seller's details and WhatsApp contact; `lume-cli`, to invite a seller and turn Cellar on | Planned |
| 2 | Catalogue | Add and edit wines, their formats and prices, photos, tasting notes and technical sheets | Planned |
| 3 | Shared catalogue | The link a seller shares: browse and filter by producer, region and grape; a page per wine; contact on WhatsApp | Planned |
| 4 | Import | An agent turns a spreadsheet, a PDF or photos of labels into draft wines the seller reviews | Planned |

## Not planned

- Orders.

## Open

- **Trade price list:** a printable or downloadable list for trade buyers.
