---
id: LUME-148
title: 'A wine: remove'
status: To Do
assignee: []
created_date: '2026-12-08T15:26:05Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-147
  - LUME-144
type: feature
project: lume-console
ordinal: 123000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Catalogue, A wine's page: change and remove.

Built from `docs/pages/wine.md` (Remove; `removeWineBodyEarly`, until Shared catalogue). Designs: `#wine-remove`, `#wine-removing`, `#wine-remove-failed`, `#wine-no-remove`.

This task closes the slice. Check, in production: change a wine's price, reload and see it, then remove the wine.

Docs to update: doc-4, the seller's flow: a wine: remove.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Remove asks first, then removes the wine and goes back to Wines, without it.
- [ ] #2 A slow or failed removal shows as designed. Without `cellar:wines:remove` there's no Remove.
- [ ] #3 An end-to-end test removes a wine.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
