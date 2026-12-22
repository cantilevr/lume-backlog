---
id: LUME-351
title: A wine's formats have no label
status: Done
assignee: []
created_date: '2026-12-22T20:51:35Z'
updated_date: '2026-12-22T23:08:00Z'
labels:
  - cellar
  - console
milestone: m-5
dependencies:
  - LUME-336
type: feature
project: lume-console
ordinal: 280300
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A format is its size and units: the API no longer takes or answers a label or an id (LUME-336), so a wine's form drops the label and tells formats apart by size and units alone.

Built from lume-console `pages/add-wine.md` (Formats), `pages/wine.md`, `patterns/forms.md` (`FormatsField`) and `patterns/features.md` (`LanguageSwitch`, `FieldLabelRow`); this task changes them to match. No design change.

- Bumps the client to LUME-336's version.
- A format row is its size, its price and Remove: no label field, no language switch, no id sent.
- Two rows alike by size and units are refused on the second row's size, "This format is already listed.".
- Drops the keys `label`, `labelHint` and `listing.offer.not_found`, and `listing.label.too_long` from its shared row.
- A seller without `cellar:wines:change` sees each format by its size alone.

Docs to update: doc-4, "Where it's used", "Cellar's module in Console": the name and the tasting notes are in the account's languages; formats have no label.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A wine's form, in Add a wine and on a wine's page, has no label on its formats: each row is a size, its price and Remove
- [x] #2 Two formats of the same size and units are refused on the second one's size, "This format is already listed.", before anything is sent
- [x] #3 Saving a wine keeps its formats with their new prices, and a format whose size or units changed is saved as that size
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
A format is its size and units (LUME-336, client 5.0.0): the form drops the label and the id.

- Bump `@cantilevr/lume-api-client` to 5.0.0.
- `model/wine.ts`: `Offer` loses `id` and `label`; `NewOffer` and `OfferChange` go, `NewWine.offers` is `Offer[]` and `WineChange` is `NewWine` with its version. `wineOf`, the wine page's form values and `useWineLanguages`' `sendable` stop carrying the label and id.
- `FormatsField`: a row is its size, its `MoneyField` and Remove; no `TranslatedField`, no `languages` prop, no `label`/`labelHint` text. A row added holds `volumeMl`, `units` and `price` as `null`.
- `duplicateOffers(offers, name)`: alike by `volumeMl` and `units` alone, as the API now compares, a row with no size alike none; refused at `offers[i].volumeMl`, so it shows under the second row's size: under its `Select` for a preset (which now registers `volumeMl` through a controller, as "no size yet" does, so the refusal takes focus there), under the millilitres on "Other". `useDuplicatesGoOnceFixed` re-checks `.volumeMl`.
- Messages: drop `label`, `labelHint`, `listing.offer.not_found`, and `listing.label.too_long` from its shared row; `listing.offer.repeated` leaves `textFor`'s Console bugs, since the API no longer answers it.
- Docs: `pages/add-wine.md` (Formats, text), `pages/wine.md` (Save sends no id; read-only formats by size), `patterns/forms.md` (`FormatsField`, `TranslatedField`), `patterns/features.md` (`LanguageSwitch`, `FieldLabelRow`), `patterns/errors.md` (`listing.offer.repeated`).
- Tests: `FormatsField`'s and the wine pages' unit tests updated (no label; duplicate by size, on the size).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Client 5.0.0 also carries LUME-335's `cellar.ids.too_many`, from the public wines-by-id call Console never makes. Agreed: it gets a sentence in `cellar`, "Up to {{max}} wines." / "Até {{max}} vinhos.", as `cellar.seller.not_found` has, noted in `patterns/errors.md`.
- The format's label was the only user of `TranslatedField`'s `placeholder` and `isLabelHidden`, of `FieldFrame`'s switch after the control, and of `ui/`'s `FieldControlRow`; they're removed, with their tests and docs.
- A preset row's size now holds `volumeMl` as a registered field (`RowSize`, which was `NoSizeYet`), so the duplicate refusal lands on it and takes focus; leaving it before Save checks it, so a size picked that's already listed is refused once left, as the label was before.
- The read-only formats (`WineDetails`) already showed the size and price alone; only `wine.md`'s "without its label" goes.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/88
<!-- SECTION:FINAL_SUMMARY:END -->
