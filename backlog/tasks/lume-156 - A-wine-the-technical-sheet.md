---
id: LUME-156
title: 'A wine: the technical sheet'
status: To Do
assignee: []
created_date: '2026-12-08T15:26:25Z'
updated_date: '2026-12-08T15:26:58Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-154
  - LUME-155
type: feature
project: lume-console
ordinal: 131000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 5 of Cellar: Catalogue, Technical sheets.

Built from `docs/pages/wine.md` (`SheetField`, a `FileRow`; `removeSheetBodyEarly`). Builds the `FileRow` component. Designs: `#wine-sheet-none` through `#wine-sheet-no-permission`.

It bumps the client to the version with LUME-155, adding the `cellar.sheet.*` rows.

This task closes the slice. Check, in production: upload a technical sheet and open it from the wine's page.

Docs to update: doc-4, the seller's flow: a wine: the technical sheet.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An owner uploads a PDF, opens it from the page, and removes it.
- [ ] #2 Every sheet state shows as designed, in both languages, the read-only row with a sheet included. A 409 on the sheet's buttons reloads the wine and shows the toast.
- [ ] #3 An end-to-end test uploads a PDF and opens it.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
