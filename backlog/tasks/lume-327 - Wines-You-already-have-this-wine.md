---
id: LUME-327
title: 'Wines: "You already have this wine"'
status: To Do
assignee: []
created_date: '2026-12-18T23:02:00Z'
labels:
  - cellar
  - console
milestone: m-4
dependencies:
  - LUME-326
type: feature
project: lume-console
ordinal: 272000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 5 of Cellar: Agents, A duplicate wine is refused, in Console and from an agent.

Built from lume-console `pages/add-wine.md`, `pages/wine.md` (the duplicate alert), `patterns/forms.md`
(`linkFor`). Designs: `#add-wine-duplicate`, `#wine-duplicate`.

Bumps the client to the version with "cellar: a duplicate wine is refused".

This task closes the slice. Once the slice lands with the "land milestone" workflow, `deliver` off
(doc-6), check, in production: adding a wine the test account has is
refused, and "Open it" opens it.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 On Add a wine and a wine's page, `cellar.wine.duplicate` shows "You already have this wine." above Save, with "Open it" opening the other wine; the form keeps its values
- [ ] #2 An end-to-end test adds the same wine twice and opens the first from the alert
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
