---
id: LUME-145
title: 'A wine: the page and its form'
status: To Do
assignee: []
created_date: '2026-12-08T15:25:57Z'
updated_date: '2026-12-11T09:58:09Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-142
  - LUME-144
  - LUME-184
  - LUME-185
  - LUME-186
type: feature
project: lume-console
ordinal: 120000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Catalogue, A wine's page: change and remove.

Built from `docs/pages/wine.md` (the page, the form's states). The header shows the wine's status as a badge. Publish, Unpublish and `MissingAlert` come in LUME-150. The form sends the whole wine, with `sends: 'whole'` on `useLumeForm`.

It bumps the client and adds `cellar.wine.incomplete` and the `missing.*` keys, since a change can be refused as incomplete (LUME-143).

Designs: `#wine-stale`, `#wine-one-language`, `#wine-gone`, `#wine-save-incomplete`.

Docs to update: doc-4, the seller changing a wine.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The wine's page shows its header and the form, filled in. Saving changes it, and Discard puts back what's saved.
- [ ] #2 A save refused as stale keeps what you typed and offers "Load the latest". A wine removed by someone else shows "This wine was removed.", and an address whose wine id isn't a UUID shows Page not found.
- [ ] #3 A save refused as incomplete shows the form's alert, naming what's missing. Without `cellar:wines:view`, the page shows "No access", checked by a route test.
- [ ] #4 An end-to-end test opens a wine by its address, changes its price and sees it after a reload.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
