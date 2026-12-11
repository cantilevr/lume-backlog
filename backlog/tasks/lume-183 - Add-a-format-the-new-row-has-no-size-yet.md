---
id: LUME-183
title: 'Add a format: the new row has no size yet'
status: In Progress
assignee: []
created_date: '2026-12-11T01:05:51Z'
updated_date: '2026-12-11T01:28:00Z'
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
- [ ] #1 "Add a format" adds a row with no size chosen, showing the size's placeholder, and moves focus to its size.
- [ ] #2 Leaving a row's size without choosing one, or pressing Save, shows the size's refusal under it, and nothing is sent.
- [ ] #3 Two rows without a label are refused as alike only once they share a size and units.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Design first, agreed before code: the state is drawn in cantilevr/lume-designs#8 ([`#add-wine-no-size`](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#add-wine-no-size)), and `docs/pages/add-wine.md` (Formats, States, Text) says it in this pull request's first commit. No code until both are signed off.

Then, in `FormatsField`:

- "Add a format" appends a row with no `volumeMl` and no `units`; `FormatsField` loses its `added` prop, and `WineForm` its `newFormat` for added rows (the starting row stays 750 ml).
- A row's size has three states: a preset, Other, or none chosen. With none, the `Select` shows `text.sizeChoose` as its placeholder, and shows neither the millilitres nor the units.
- The refusal: with no size, the schema refuses the row's `volumeMl` and `units`; the size shows one sentence for both, `text.sizeRequired`, under it, marked invalid, as `MoneyField`'s `requiredText` replaces the schema's sentence. Once a size is picked the refusal goes, as an error does as you type.
- Leaving the size: the size isn't a react-hook-form field of its own (Other's `NumberField`s hold `volumeMl` and `units`), so leaving its trigger with its list closed checks the row's `volumeMl` and `units`. Opening the list moves focus into it, and that isn't leaving.
- `duplicateOffers` counts a row with no size as alike none.
- New text keys `sizeChoose` and `sizeRequired`, in both languages; `docs/patterns/forms.md` (`FormatsField`) follows.

Tests: one per criterion, in `formats-field.test.tsx`, and `add-wine-page`'s for the added row.
<!-- SECTION:PLAN:END -->
