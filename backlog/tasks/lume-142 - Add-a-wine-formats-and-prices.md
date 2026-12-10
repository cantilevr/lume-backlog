---
id: LUME-142
title: 'Add a wine: formats and prices'
status: In Progress
assignee: []
created_date: '2026-12-08T15:25:50Z'
updated_date: '2026-12-10T22:52:00Z'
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
- [ ] #1 An owner adds formats, a standard size, a case or another size in ml, each with a price and "IVA incluído", and removes them.
- [ ] #2 A refusal on `offers[2].price` lands on that row's price.
- [ ] #3 An end-to-end test adds a wine with two formats.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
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
  - `useLumeForm` takes `checks(values)`: refusals shaped as the API's, `{field, code}`, run after the schema, read by `textFor`. `FormatsField`'s file exports `offerChecks`, the duplicate: size, units and label, trimmed, refused on the second row's `label`.
  - A refusal from the API moves focus to the deepest field registered on its path (`offers.2.price`), not its first segment, which isn't a field for a list.
- **Cellar**: `WineForm` draws `FormatsField` last; `AddWinePage` starts with one 750 ml row without a price and passes `offerChecks`; the cellar text gains the formats' keys.
- **Tests**: `RepeatedRows`, `Select` (heights), `MoneyField`, `NumberField`'s new props, `FormatsField` (presets, Other, add, remove, at 20, a refusal on `offers.2.price` under that row's price), `useLumeForm`'s checks and focus; the page sends two formats as `offers`, refuses a format without a price before sending, shows the API's `offers[2].price` under the third row's price; e2e adds a wine with two formats and finds its price in Wines.
- **Docs**: `add-wine.md`, `forms.md`, `features.md`, `testing.md`.
<!-- SECTION:PLAN:END -->
