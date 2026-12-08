---
id: LUME-131
title: 'cellar: the tables and the repository'
status: To Do
assignee: []
created_date: '2026-12-08T15:25:23Z'
updated_date: '2026-12-08T15:26:57Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-130
type: feature
project: lume-api
ordinal: 106000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from cellar `persistence.md` and `application.md` (`WineStore`, `WineReader`). Builds: - `cellar.wine`, with its policy, history, check constraints and list index, and `cellar.wine_grape`, with its constraints, the index `wine_grape_grape_key` included; - the collation `cellar.pt_primary`; - `WineRepository` (`insert`, `find`), `JooqWineRepository`, `WineRecord` and `WineReader`'s `get`.

The tables move here from the module's task, so each is reviewable in one sitting. `sheet_key` is in `cellar.wine` from here, empty until LUME-155.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A wine is stored with its facts, its grapes in order and its listing's id, and read back in its account alone.
- [ ] #2 A wine saved with two grapes differing only in case or accents is refused with `cellar.grapes.duplicate`, even when the domain's check is bypassed.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
