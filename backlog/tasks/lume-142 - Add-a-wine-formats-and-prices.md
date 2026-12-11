---
id: LUME-142
title: 'Add a wine: formats and prices'
status: Done
assignee: []
created_date: '2026-12-08T15:25:50Z'
updated_date: '2026-12-10T23:27:00Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-134
  - LUME-141
  - LUME-180
type: feature
project: lume-console
ordinal: 117000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `docs/pages/add-wine.md` (`FormatsField`, `RepeatedRows`, shadcn's `Select` for the size). Designs: `#add-wine-refused-format`, `#add-wine-other-size`, `#add-wine-too-many-formats`.

This task closes the slice. Check, in production: in an account with Cellar on, add a wine with two formats, and see it in Wines and counted on the home.

Docs to update: doc-4, the seller's flow: add a wine: formats and prices.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 An owner adds formats, a standard size, a case or another size in ml, each with a price and "IVA incluído", and removes them.
- [x] #2 A refusal on `offers[2].price` lands on that row's price.
- [x] #3 An end-to-end test adds a wine with two formats.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/add-wine.md` (Formats, its states and text), `docs/patterns/forms.md`, `docs/patterns/features.md` and `docs/patterns/testing.md`. Designs: `#add-wine-refused-format`, `#add-wine-other-size`, `#add-wine-too-many-formats`.

Depends on LUME-180 (lume-api#73): an offer's price above zero comes from the spec, so this moves to `@cantilevr/lume-api-client` 3.x, whose `codeOf` gives `listing.offer.price_invalid` on `offers.N.price.cents`.

Agreed in chat:
- **Rows as the design draws them**: compact, each input with a label only screen readers read; "VAT included." once, under the "Formats and prices" legend; the label's hint as its placeholder. `add-wine.md` follows.
- **An offer's price above zero comes from the spec** (LUME-180); **two rows alike** is Console's own check, before sending, shown under the second row's label, "This format is already listed.".
- **A price that isn't one** ("12,505", "abc") reads `priceDecimals`: "Up to two decimals, such as 12,50." / "Até duas casas decimais, como 12,50.".

How:
- **`ui/`**: shadcn's `Select`, added with its CLI, with `--control-height`; `RepeatedRows`: rows, each with its fields and a Remove icon button, and "Add" under them, disabled with a hint at the limit.
- **`platform/forms`**:
  - `FormatsField`: react-hook-form's `useFieldArray` on `offers`, at most 20. Each row: the size, a `Select` of the presets (375, 500, 750 ml, Magnum, cases of 6 and 12) and Other; with Other, `NumberField`s for the millilitres ("ml" after) and the units ("x" before). A row shows Other once the seller picks it, and a row that doesn't match a preset opens on it; picking Other keeps the row's size to edit. "Add a format" adds a 750 ml row and moves focus to its size; Remove moves it to "Add a format".
  - `MoneyField`: a price typed in euros, comma or point, held as `Money` (`{cents, currency: 'EUR'}`) at `offers.N.price`; empty, it holds none, and the schema's refusal reads `requiredText`, "Enter the price."; text that isn't a price reads `invalidText`. Its error is the one at `price.cents` (before sending), else at `price` (the API's). "€" after the input.
  - `NumberField` gets `requiredText`, shown when emptied and refused ("Enter the millilitres.", "Enter 1 or more."), and `prefix`.
  - `useLumeForm` takes `checks(values)`: refusals shaped as the API's, `{field, code}`, run after the schema, read by `textFor`. `FormatsField`'s file exports `duplicateOffers`, the duplicate: size, units and label, case and accents ignored as the API compares them, refused on the second row's `label`.
  - A refusal from the API moves focus to the deepest field registered on its path (`offers.2.price`), not its first segment, which isn't a field for a list.
- **Cellar**: `WineForm` draws `FormatsField` last; `AddWinePage` starts with one 750 ml row without a price and passes `offerChecks`; the cellar text gains the formats' keys.
- **Tests**: `RepeatedRows`, `Select` (heights), `MoneyField`, `NumberField`'s new props, `FormatsField` (presets, Other, add, remove, at 20, a refusal on `offers.2.price` under that row's price), `useLumeForm`'s checks and focus; the page sends two formats as `offers` and refuses a format listed twice before sending; `FormatsField`'s test refuses a format without a price and shows the API's `offers[2].price` under the third row's price; e2e adds a wine with two formats and finds its price in Wines.
- **Docs**: `add-wine.md`, `forms.md`, `features.md`, `testing.md`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed in chat: a rule Console needs before sending goes into the spec first. LUME-180 (lume-api#73) added `listing.offer.price`, released as `@cantilevr/lume-api-client` 3.0.0 (a breaking change by oasdiff), which this moves to; nothing else in Console changed with it.
- A money's own rule is on its `cents`, so before sending the price's refusal is at `offers.N.price.cents`, and the API's at `offers[N].price`: `MoneyField` reads both.
- A price shows both decimals ("12,50", "12.50" in English), as the page doc writes it, while what's typed stays as typed; `NumberField` and `MoneyField` share the typed text through `useNumberText`.
- `useLumeForm`'s focus on an API refusal took the path's first segment, which for a list (`offers`) isn't a field, so nothing took focus; it now takes the deepest field registered on the path.
- The row layout lives in `ui/`, as `RepeatedRow` and `RepeatedRowField` (narrow, medium, wide), so `platform/` passes no `className`; shadcn's `Select` trigger is as wide as its field, and a control tall.
- The presets and every sentence come from Cellar (`WineForm`) as props, so `FormatsField` knows no wine: Menu's formats can give their own.
- `formatDuplicate` in the page doc's text is gone: the check gives the API's own code, `listing.offer.duplicate`, whose sentence is the same.
- From a fresh review: Console compared labels trimmed only, while the API ignores case and accents (lume-api `listing/domain.md`), so "Garrafeira" and "garrafeira" passed Console and were refused on `offers`, with no field to show it under; they're compared as the API does now.
- From the same review: a duplicate's refusal stayed after the rows were told apart, since react-hook-form checks again only the field that changed, and a size picked sets the values without checking; any change to the rows now checks again the labels refused as duplicates. Removing a format at the limit lost focus, as "Add a format" was still disabled when focused; focus moves after the render now. "VAT included." describes each price, for a screen reader.
- Left as is, and documented: a refusal of `offers` as a whole moves no focus (only a race can cause it now); the size's `Select` is disabled while saving, since Radix's has no read-only; e2e sees the cheapest format in Wines, as the table shows only that one.
- jsdom lacks the pointer capture and `scrollIntoView` Radix's `Select` calls; `test/setup-jsdom.ts` gives them.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/36
<!-- SECTION:FINAL_SUMMARY:END -->
