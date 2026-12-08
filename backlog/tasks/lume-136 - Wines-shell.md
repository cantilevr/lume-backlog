---
id: LUME-136
title: Wines' shell
status: To Do
assignee: []
created_date: '2026-12-08T15:25:35Z'
updated_date: '2026-12-08T15:26:57Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-135
  - LUME-134
type: feature
project: lume-console
ordinal: 111000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `docs/pages/wines.md`. Builds Wines, showing only "No wines yet" for now; LUME-138 brings the table. It comes before the home's card because a typed link fails the type check until its route exists. "Add a wine" comes with its page, LUME-141.

Design: `#wines-none`.

Docs to update: doc-4, the seller's flow: opening Cellar.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Cellar's sidebar entry opens Wines, which says "No wines yet" in an account with none.
- [ ] #2 An end-to-end test opens Wines in a new account.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
