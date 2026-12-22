---
id: LUME-336
title: A wine's format is its size and units
status: In Review
assignee: []
created_date: '2026-12-22T19:16:25Z'
updated_date: '2026-12-22T20:51:35Z'
labels:
  - cellar
  - agents
milestone: m-5
dependencies: []
type: feature
project: lume-api
ordinal: 280000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A format sent without its id is a new one, so buyers' carts drop it; one kept under its id but given another size changes under the buyer. So a format is its size and units: it has no label, and the API neither takes nor answers an offer's id. A change matches each format sent to the wine's own by quantity and units: one alike keeps its id, with the price sent; the others are new; the wine's formats not sent are removed. The id stays inside the API, for Orders and Stock to point at.

Built from listing `domain.md` (An offer; An offer's id) and `application.md` (the front door's mapping), cellar `web.md`, `mcp.md` (each description tells the agent…), and the use cases `add-wine.md`, `change-wine.md`, `get-wine.md`, `list-wines.md` and `list-seller-wines.md`; this task changes them to match. The descriptions are in `ChangeWineTool.kt` and `WineTerms.kt`.

```mermaid
classDiagram
  class Listing {
    +change(edit, languages) Boolean
    +changeOffers(offers) Boolean
  }
  class ListingEdit {
    +TranslatedText? name
    +TranslatedText? description
    +List~Offer~ offers
  }
  class Offer {
    +OfferId id
    +Quantity? quantity
    +Int units
    +Money price
    +of(id, quantity, units, price)$ Offer
    +isLike(other) Boolean
  }
  Listing ..> ListingEdit : change
  ListingEdit --> Offer
  Listing "1" --> "*" Offer
```

`EditedOffer`, `Kept` and `Added` go, and so do `Offer.label` and `LABEL_MAX`. Two offers are alike when their quantity and units are the same.

```mermaid
sequenceDiagram
  participant St as WineStore
  participant LA as ListingApi
  participant L as Listing
  participant DB as Postgres
  St->>LA: change(account, wine, listing, languages), its offers without ids
  LA->>LA: FrontDoorTypes: each offer sent gets OfferId.new(clock)
  LA->>L: change(edit, languages)
  L->>L: changeOffers(offers): two alike refused, listing.offer.duplicate; one alike a stored offer keeps its id, with the price sent; the rest are new; stored offers not sent are dropped
  LA->>DB: the listing, its offers and texts, if they changed
```

- The requests and responses lose each offer's `id` and `label`: Console's, the public ones and the agents' tools; `openapi.json` and `mcp-tools.json` follow.
- Drops `listing.label.too_long`, `listing.offer.not_found`, `listing.offer.repeated` and the malformed `offers[i].id`.
- A migration drops the offers' labels and their texts. Production has one account, with no label and no two alike formats on a wine (checked 2026-12-22), so it loses nothing.
- `cellar_change_wine`'s description and `WINE_TERMS` say a format is matched by its size and units, and lose the label.

Docs to update: doc-4, "What a wine holds", "Price per format": a format has no label, and two formats alike in size and units are refused. doc-9 (Glossary), "Offer": an offer is told apart by its quantity and units.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A wine's formats are sent and answered by size and units, with no label and no id, in Console's endpoints, the public ones and the agents' tools
- [ ] #2 Changing a wine keeps a format sent with the same size and units, at the price sent; one of a new size or units is a new format, and one left out is removed
- [ ] #3 Two formats of one wine with the same size and units are refused
- [ ] #4 cellar_change_wine's description says a wine's formats are told apart by size and units, so a format given another size is a new one and buyers' carts drop the old
- [ ] #5 A wine saved before keeps its formats, their sizes, units and prices, without labels
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
`cellar_change_wine`'s description says an offer without an `id` is new, but not what that costs. Reword that sentence in `ChangeWineTool.kt` to match cellar `mcp.md` ("Each description tells the agent…"): an offer kept is sent back with its `id`, since one without is a new one and buyers' carts drop the old. The tool's JSON names formats "offers" (Glossary: Cellar calls a wine's offers formats), so the description says "offer". `ChangeWineToolTest` pins the description; update its expected text.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `docs/modules/cellar/mcp.md` already states this; no API doc changes.
- Built on `lume-335/seller-wines-by-id`; once it merged, `cellar/cart` was merged in and the pull request retargeted there.
<!-- SECTION:NOTES:END -->
