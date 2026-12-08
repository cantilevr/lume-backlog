---
id: LUME-139
title: The home's Cellar card
status: To Do
assignee: []
created_date: '2026-12-08T15:25:43Z'
updated_date: '2026-12-08T15:26:58Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-138
  - LUME-134
type: feature
project: lume-console
ordinal: 114000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `docs/pages/home.md` and `docs/patterns/features.md` (`app/modules.ts`). Builds `ModuleCard` and `CellarCard`. Its "Add a wine" comes with that page, LUME-141.

Designs: `#home-cellar`, `#home-cellar-empty`, `#home-cellar-failed`.

Docs to update: doc-4, the seller's flow: the home's Cellar card.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 With Cellar on and `cellar:wines:list`, the home shows the card with "12 published, 3 drafts" and "Open Cellar", to Wines, or "No wines yet." when there are none.
- [ ] #2 Without `cellar:wines:list`, or while Cellar is off, there's no card.
- [ ] #3 If the counts can't load, the card says so and the rest of the home shows. The counts refresh when you come back to the tab.
- [ ] #4 An end-to-end test signs in to an account the seed made with Cellar on, and sees its card.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
