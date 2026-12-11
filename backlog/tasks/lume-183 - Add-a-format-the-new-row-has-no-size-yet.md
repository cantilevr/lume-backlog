---
id: LUME-183
title: 'Add a format: the new row has no size yet'
status: To Do
assignee: []
created_date: '2026-12-11T01:05:51Z'
updated_date: '2026-12-11T01:08:30Z'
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
