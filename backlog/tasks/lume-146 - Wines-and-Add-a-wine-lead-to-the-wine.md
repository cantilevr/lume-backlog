---
id: LUME-146
title: Wines and Add a wine lead to the wine
status: To Do
assignee: []
created_date: '2026-12-08T15:26:00Z'
updated_date: '2026-12-08T15:26:58Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-145
  - LUME-144
type: feature
project: lume-console
ordinal: 121000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Catalogue, A wine's page: change and remove.

Built from `docs/pages/wines.md` and `docs/pages/add-wine.md`. Ends LUME-141's stopgap.

Docs to update: doc-4, the seller adding a wine.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Wines' rows link to the wine's page.
- [ ] #2 Saving a new wine in Add a wine opens its page, not Wines.
- [ ] #3 An end-to-end test adds a wine and lands on its page, then opens it again from Wines.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
