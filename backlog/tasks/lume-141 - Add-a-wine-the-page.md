---
id: LUME-141
title: 'Add a wine: the page'
status: To Do
assignee: []
created_date: '2026-12-08T15:25:48Z'
updated_date: '2026-12-08T15:26:58Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-140
  - LUME-134
type: feature
project: lume-console
ordinal: 116000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `docs/pages/add-wine.md`. Designs: `#add-wine`, `#add-wine-filled`, `#add-wine-one-language`, `#add-wine-too-many-grapes`, `#add-wine-saving`, `#add-wine-failed`, `#add-wine-leave`, and Wines' `#wines-read-only`.

Saving lands on Wines for now. That's a stopgap until the wine's page exists: LUME-146 makes it open the new wine's page, as add-wine.md says.

Docs to update: doc-4, the seller's flow: add a wine: the page.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An owner fills in the producer, name, region, grapes, vintage, alcohol and notes, saves a draft, and lands on Wines with it listed. `/wines/new` needs `cellar:wines:add`.
- [ ] #2 "Add a wine" shows in Wines' header, in its empty state and on the home's card, only with `cellar:wines:add`.
- [ ] #3 The API's refusals land on their fields. Alcohol is typed in percent, and leaving with changes asks first.
- [ ] #4 An end-to-end test adds a wine and finds it in Wines.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
