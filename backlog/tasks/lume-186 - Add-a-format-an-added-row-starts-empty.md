---
id: LUME-186
title: 'Add a format: an added row starts empty'
status: In Progress
assignee: []
created_date: '2026-12-11T09:58:05Z'
updated_date: '2026-12-11T10:16:00Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies: []
type: bug
project: lume-console
ordinal: 117500
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Found in LUME-183's review. A format added where a removed row was takes that row's price and label from the values the form opened with. React-hook-form fills a new field from those values by position, and they don't move when a row is removed. Add a wine opens without a price, so it can't happen there. On the wine's page (LUME-145), removing a format and then adding one would show the removed row's price and label, and that would count as a change. Added rows already start with no size (LUME-183).

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A format added after one is removed starts with no price and no label, whatever the removed row held.
- [ ] #2 Such a row counts as no change until something is entered in it.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `FormatsField`'s Add appends a whole empty row, `volumeMl`, `units`, `price` and `label` all `null`, so none of them falls back on the defaults of a row removed from its place.
- LUME-184 already counts a row with nothing in it as no change, so such a row is no change until something is entered.
- Tests in `formats-field.test.tsx`: a form opened with two priced and labelled formats, one removed and one added; the added row shows no price and no label, and the form counts it as no change.
- Docs: `docs/patterns/forms.md`, `FormatsField`: a row added holds nothing, not only no size.
<!-- SECTION:PLAN:END -->
