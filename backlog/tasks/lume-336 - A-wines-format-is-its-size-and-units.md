---
id: LUME-336
title: A wine's format is its size and units
status: Done
assignee: []
created_date: '2026-12-22T19:16:25Z'
updated_date: '2026-12-22T21:41:00Z'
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
- [x] #1 A wine's formats are sent and answered by size and units, with no label and no id, in Console's endpoints, the public ones and the agents' tools
- [x] #2 Changing a wine keeps a format sent with the same size and units, at the price sent; one of a new size or units is a new format, and one left out is removed
- [x] #3 Two formats of one wine with the same size and units are refused
- [x] #4 cellar_change_wine's description says a wine's formats are told apart by size and units, so a format given another size is a new one and buyers' carts drop the old
- [x] #5 A wine saved before keeps its formats, their sizes, units and prices, without labels
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
A format (an offer) becomes its size and units: no label, and no id in any request or answer. The offer keeps an internal id, which Orders and Stock will point at.

- **listing domain:** `Offer` loses `label` and `LABEL_MAX`; `isLike` is the same quantity and units. `ListingEdit`, `EditedOffer`, `Kept` and `Added` go: `Listing.change` takes a `ListingContent`, as `create` does. `changeOffers(offers)` keeps, for each offer sent, the id of the stored offer it's like, with the price sent; the rest are new, and stored offers not sent are dropped. Two alike stay `listing.offer.duplicate`. `listing.label.too_long`, `listing.offer.not_found` and `listing.offer.repeated` go.
- **listing front door:** `ListingInput`/`OfferInput` merge into `NewListing`/`NewOffer` (agreed); `ListingApi.change` takes a `NewListing`. `ListingOffer` loses `id` and `label`. `FrontDoorTypes.content` serves create, check and change.
- **persistence:** `V2__drop_offer_labels.sql` deletes the labels' texts and drops `offer.label_text_id`; the repository loses its label handling; jOOQ classes regenerated.
- **cellar:** one `OfferRequest(volumeMl, units, price)` for add and change, one `OfferView`/`OfferResponse` for Console's and the public wine (agreed merges); `WineForm.listing` builds both; `ChangeWine.Command.listing` is a `NewListing`. Controllers stop listing the removed codes.
- **agents:** `WINE_TERMS` loses the label; `cellar_change_wine` says offers are told apart by `volumeMl` and `units`, so one given another size is new and buyers' carts drop the old. `mcp-tools.json` regenerated.
- **spec:** `openapi.json` regenerated. Breaking: labelled `breaking-change`, as agreed.
- **docs:** listing's `domain.md`, `application.md`, `persistence.md`, `web.md`, `testing.md`; cellar's `web.md`, `application.md` (and the Import design's `DraftOffer`), `domain.md`, `mcp.md`, `testing.md`, `use-cases/add-wine.md`, `use-cases/change-wine.md`; shared's `values.md`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Production (one account, 40 wines, 50 formats) has no label and no two formats of one size and units on a wine (checked through the agents' tools, 2026-12-22), so the migration loses nothing.
- Agreed: the identical pairs left by dropping `id` and `label` are merged (`NewOfferRequest`/`OfferRequest`, `PublicOfferView`/`OfferView`, `PublicOfferResponse`/`OfferResponse`, `ListingInput`/`NewListing`); `ListingEdit` merged into `ListingContent` by the same reasoning.
- Agreed: the contract change breaks, with the `breaking-change` label, rather than adding next to the old as `patterns/requests.md` says: Console, Cellar and the API land together with the milestone, and only a Console tab open across the deploy would be refused when saving.
- Stored answers of earlier change commands no longer read as today's `WineView` and are answered `command.already_done`, as `CommandJson.replay` already does; no command log change.
- The Import design (`cellar/application.md`, not built) loses its `DraftOffer.label`.
- No test runs a migration over existing data, so criterion 5 is a staging check.
- Review: the migration's `returning` answered the updated row, so the labels' texts were never deleted; it returns `old.label_text_id` now (checked on Postgres by the reviewer). Also fixed: the TypeScript client tests that still expected labels, `domain.md`'s `change` signature, `WineBuilder.aText`'s leftover limit of 80, an unused import. No point left open.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/152
<!-- SECTION:FINAL_SUMMARY:END -->
