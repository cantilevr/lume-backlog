---
id: LUME-245
title: Wines warns without WhatsApp; removing names the shared link
status: To Do
assignee: []
created_date: '2026-12-15T00:45:07Z'
labels:
  - cellar
  - console
milestone: m-3
dependencies:
  - LUME-244
type: feature
project: lume-console
ordinal: 203000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 5 of Cellar: Shared catalogue, Console points to the shared link.

Built from lume-console `pages/wines.md` (`noWhatsappContact`, the remove dialogs). Designs: `#wines-no-whatsapp`.

`removeWineBodyEarly` and `removeSheetBodyEarly` go.

This task closes the slice. Check, in production: Wines' link opens the catalogue.

Docs to update: doc-4, "Where it's used": Console's shared link.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Without WhatsApp, Wines shows `noWhatsappContact` above the table, with "Add WhatsApp" for whoever may change the details
- [ ] #2 Removing a wine, or its sheet, says it leaves the shared link
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
