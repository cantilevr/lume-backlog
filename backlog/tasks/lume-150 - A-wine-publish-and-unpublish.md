---
id: LUME-150
title: 'A wine: publish and unpublish'
status: To Do
assignee: []
created_date: '2026-12-08T15:26:10Z'
updated_date: '2026-12-08T15:26:58Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-148
  - LUME-149
type: feature
project: lume-console
ordinal: 125000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Catalogue, Publishing.

Built from `docs/pages/wine.md` (Publish, `MissingAlert`, the button-409 toast). Designs: `#wine-draft-missing`, `#wine-draft-complete`, `#wine`, `#wine-publishing`, `#wine-save-before-publish`, `#wine-publish-failed`, `#wine-unpublish-failed`, `#wine-publish-incomplete`, `#wine-changed-on-button`, `#wine-no-publish`.

It bumps the client to the version with LUME-149, adding its codes.

This task closes the slice. Check, in production: publish a wine and see the home's published count go up.

Docs to update: doc-4, the seller's flow: a wine: publish and unpublish.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Publish is off while something is missing, and the alert names what's missing ("the producer, the alcohol and a format").
- [ ] #2 Publishing with unsaved changes asks to save first. Unpublish takes it back to a draft. A 409 on Publish, Unpublish or Remove reloads the wine and shows the toast. Without `cellar:wines:publish` or `:unpublish` there's no Publish or Unpublish.
- [ ] #3 An end-to-end test publishes a wine and sees it Published in Wines.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
