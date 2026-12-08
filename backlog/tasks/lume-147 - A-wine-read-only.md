---
id: LUME-147
title: 'A wine: read only'
status: To Do
assignee: []
created_date: '2026-12-08T15:26:02Z'
updated_date: '2026-12-08T15:27:09Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-146
  - LUME-144
type: feature
project: lume-console
ordinal: 122000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Catalogue, A wine's page: change and remove.

Built from `docs/pages/wine.md` (`WineDetails`). Design: `#wine-read-only`.

Docs to update: doc-4, the seller's flow: a wine: read only.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Without `cellar:wines:change`, the wine shows as values: "Not set" muted where empty, the formats as a list, no photo field, and the sheet's row showing "Not set". The read-only sheet row with a sheet comes with LUME-156.
- [ ] #2 It shows as designed, in both languages, checked by route and component tests with an account builder lacking `cellar:wines:change`; there's no end-to-end test, since only `OWNER` exists.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
