---
id: LUME-188
title: 'Add a wine: grapes and formats take their maxima from the API client'
status: To Do
assignee: []
created_date: '2026-12-11T12:10:59Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-187
type: chore
project: lume-console
ordinal: 119600
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Catalogue, A wine's page: change and remove.

`wine-form.tsx` writes `maxGrapes = 10` and `maxFormats = 20` itself, because the spec did not hold them before LUME-187. Now the API client exports both, so the form takes them from it and Console writes no limit of its own, as `forms.md` says every rule comes from the spec.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The wine form takes its grape and format maxima from the API client: Console writes neither 10 nor 20.
- [ ] #2 Adding an 11th grape or a 21st format is refused with the same message as before.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
