---
id: LUME-183
title: 'Add a format: the new row has no size yet'
status: Done
assignee: []
created_date: '2026-12-11T01:05:51Z'
updated_date: '2026-12-11T06:56:00Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-182
type: feature
project: lume-console
ordinal: 117200
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
"Add a format" adds a 750 ml row, and a new wine starts with a 750 ml row, so the added row is always a copy of the first until the seller changes it: leaving its empty label shows "This format is already listed." for a size they never picked. A second format is almost never a second 750 ml, so the added row starts with no size and the seller picks one; focus already moves to its size. The starting row stays 750 ml.

Agreed in chat (2026-12-11), over two alternatives: adding the preset after the last row's size (it guesses, and can still copy an earlier row), and checking duplicates only on Save (no early warning).

Design first: the row with no size, its placeholder and its refusal are drawn as a new state in the Add a wine designs, and `docs/pages/add-wine.md` (Formats, States, text) is updated with their text in both languages, agreed before code. Agreed in chat: the placeholder, "Choose a size" / "Escolha um formato", and the refusal, "Choose the size." / "Escolha o formato.", as "Enter the price." / "Escreva o preço.".

Docs to update: doc-4, the seller's flow: add a wine: formats and prices.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 "Add a format" adds a row with no size chosen, showing the size's placeholder, and moves focus to its size.
- [x] #2 Leaving a row's size without choosing one, or pressing Save, shows the size's refusal under it, and nothing is sent.
- [x] #3 Two rows without a label are refused as alike only once they share a size and units.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Design first, agreed before code: the state is drawn in cantilevr/lume-designs#8 ([`#add-wine-no-size`](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#add-wine-no-size)), and `docs/pages/add-wine.md` (Formats, States, Text) says it in this pull request's first commit. Both signed off on 2026-12-11.

Then, in `FormatsField`:

- "Add a format" appends a row with no `volumeMl` and no `units`; `FormatsField` loses its `added` prop, and `WineForm` its `newFormat` for added rows (the starting row stays 750 ml).
- A row's size has three states: a preset, Other, or none chosen. With none, the `Select` shows `text.sizeChoose` as its placeholder, and shows neither the millilitres nor the units.
- The refusal: with no size, the schema refuses the row's `volumeMl` and `units`; the size shows one sentence for both, `text.sizeRequired`, under it, marked invalid, as `MoneyField`'s `requiredText` replaces the schema's sentence. Once a size is picked the refusal goes, as an error does as you type.
- Leaving the size: leaving its trigger with its list closed checks the row. Opening the list moves focus into it, and that isn't leaving.
- `duplicateOffers` counts a row with no size as alike none.
- New text keys `sizeChoose` and `sizeRequired`, in both languages; `docs/patterns/forms.md` (`FormatsField`) follows.

Tests: one per criterion, in `formats-field.test.tsx`, and `add-wine-page`'s for the added row.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- While a row has no size, `NoSizeYet` holds a `useController` on the row's `volumeMl`, its ref the size's trigger: leaving it marks the field touched and checks it as any field (`onTouched`), and a failed Save focuses it, as the form pattern asks. Other's millilitres `NumberField` takes the same name once Other is picked; the two are never mounted together. `register` couldn't be used: on a `<button>` it reads the button's empty `value` into the form.
- Leaving is the trigger's blur while its list is closed (`aria-expanded` isn't `true`), so opening it isn't leaving; Tab, or a click elsewhere, is. Checked in Chromium by the reviewer: mouse, Enter, Space and ArrowDown open without a refusal; Escape and a click outside put focus back on the trigger.
- One sentence for two refusals: with no size the schema refuses both `volumeMl` and `units`; the size shows `sizeRequired` for either.
- Picking a preset re-checks the row's `volumeMl` and `units` only when they were refused, so the refusal goes once fixed; picking Other clears it, since the millilitres and units are then checked once left.
- Other on a row with no size starts empty; `add-wine.md` says so.
- Review fixes:
  - Picking a size on a row with no size swaps `NoSizeYet` for the plain `Select`, which Radix then tried to focus after it was gone, leaving focus on the page. The list's `onCloseAutoFocus` now focuses the row's current trigger.
  - An added row was `{}`, so registering its `volumeMl` fell back to react-hook-form's defaults for that index: removing the starting 750 ml row and adding one gave a row on Other, 750 × 1. Added rows are now `{ volumeMl: null, units: null }`.
  - Picking Other after the size was refused carried the size's touched state to the millilitres, which share `volumeMl`, so they were checked before being left. On a row with no size, Other now resets `volumeMl` and `units` to `null`.
  - `shouldValidate` on a preset's `setValue` is now tested: without it the size's refusal stays, and shows under the millilitres once Other is picked.
- Seen in review, not changed here: a row added where a removed row was still takes that row's default price and label the same way (harmless on Add a wine, which starts without a price; it matters for the wine's page, LUME-145). And after removing a row then adding one, a failed Save focuses the row's price before its size, in react-hook-form's registration order.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/38
<!-- SECTION:FINAL_SUMMARY:END -->
