---
id: LUME-351
title: A wine's formats have no label
status: To Do
assignee: []
created_date: '2026-12-22T20:51:35Z'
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
- [ ] #1 A wine's form, in Add a wine and on a wine's page, has no label on its formats: each row is a size, its price and Remove
- [ ] #2 Two formats of the same size and units are refused on the second one's size, "This format is already listed.", before anything is sent
- [ ] #3 Saving a wine keeps its formats with their new prices, and a format whose size or units changed is saved as that size
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
