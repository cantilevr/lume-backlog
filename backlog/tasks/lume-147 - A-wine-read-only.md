---
id: LUME-147
title: 'A wine: read only'
status: Done
assignee: []
created_date: '2026-12-08T15:26:02Z'
updated_date: '2026-12-11T15:56:00Z'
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
- [x] #1 Without `cellar:wines:change`, the wine shows as values: "Not set" muted where empty, the formats as a list, no photo field, and the sheet's row showing "Not set". The read-only sheet row with a sheet comes with LUME-156.
- [x] #2 It shows as designed, in both languages, checked by route and component tests with an account builder lacking `cellar:wines:change`; there's no end-to-end test, since only `OWNER` exists.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `docs/pages/wine.md` (the "Without `cellar:wines:change`" state, `WineDetails`), `docs/patterns/access.md` (a page you may see but not change) and the design `#wine-read-only`.

- `WinePage` keeps its header and chooses below it by `can("cellar:wines:change")`: the form as before, or the read-only part. The form's hooks move into a `WineEditor` part, as Details' `DetailsForm` does, so a reader makes no form.
- Read only: `SheetField`, which before LUME-156 is only the legend "Technical sheet" and "Not set", muted; then a `Separator`; then `WineDetails`, a `DescriptionList` of producer, name, region, grapes, vintage, alcohol, tasting notes and formats, with "Not set" muted where empty. There's no `PhotoField`: the photo is the header's thumbnail.
- Name and notes follow the header title's rule (`wineName`'s, now `translatedIn`). Grapes are joined with ", ", as designed. Alcohol goes through a new `formattedPercent`.
- The formats are a list (`DescriptionLines`, new in `ui/`), each "6 × 750 ml · €70.00" (size, then price, `sizeWithPrice`), without the label, as designed.
- Tests: route tests and a component test for `WineDetails`, using a new builder, `anOwnerWithout(["cellar:wines:change"])`, in both languages. There's no end-to-end test, since only `OWNER` exists.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: name and notes follow `wineName`'s rule; a format line is size · price, without its label, as designed.
- `SheetField` takes no props yet: with no sheet API before LUME-155/156, its only state here is "Not set". LUME-156 grows it.
- `test/builders/people.ts` gains `anOwnerWithout(permissions)`, for the pages' states without a permission (no publish, no remove come next).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/49
<!-- SECTION:FINAL_SUMMARY:END -->
