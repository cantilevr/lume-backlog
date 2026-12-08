---
id: LUME-160
title: 'Add a wine: suggestions'
status: To Do
assignee: []
created_date: '2026-12-08T15:26:35Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-159
  - LUME-158
type: feature
project: lume-console
ordinal: 135000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6 of Cellar: Catalogue, Finding wines.

Built from `docs/pages/add-wine.md` (suggestions in `ComboboxField` and `TagsField`). Designs: `#add-wine-suggestions`, `#add-wine-no-suggestions`.

This task closes the slice. Check, in production: filter Wines by a producer picked from its suggestions.

Docs to update: doc-4, the seller's flow: add a wine: suggestions.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Typing in producer, region or grapes offers the account's values, and the field still takes one that isn't suggested.
- [ ] #2 The wine's own form shows the same suggestions. Without `cellar:wines:list` the fields offer none.
- [ ] #3 An end-to-end test picks a suggested producer.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
