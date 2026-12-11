---
id: LUME-147
title: 'A wine: read only'
status: In Progress
assignee: []
created_date: '2026-12-08T15:26:02Z'
updated_date: '2026-12-11T15:45:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `docs/pages/wine.md` (the "Without `cellar:wines:change`" state, `WineDetails`), `docs/patterns/access.md` (a page you may see but not change) and the design `#wine-read-only`.

- `WinePage` keeps its header, and below it chooses by `can("cellar:wines:change")`: the form as today, or the read-only part. The form's hooks move into a `WineEditor` part, as Details' `DetailsForm`, so a reader starts no form.
- Read only: the technical sheet's row, which, with no sheet before LUME-156, is its legend "Technical sheet" and "Not set" muted; a `Separator`; then `WineDetails`, a `DescriptionList` of producer, name, region, grapes, vintage, alcohol, tasting notes and formats, "Not set" muted where empty. No `PhotoField`: the photo is the header's thumbnail.
- Name and notes read as the header's title does (`wineName`'s rule): the page's language if the account has it, else the account's main one. Grapes joined with `Intl.ListFormat`? No: with ", " as the design. Alcohol as a percentage in the page's language.
- The formats as a list, each "6 × 750 ml · 12,50 €" (size, then price), as designed, no label; size from the table's existing size helper.
- `notSet` and `sheet` added to cellar's locales from wine.md's Text.
- Tests: a route test and a component test for `WineDetails`, with an account builder lacking `cellar:wines:change`, in both languages. No end-to-end test, since only `OWNER` exists.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: name and notes follow `wineName`'s rule; a format line is size · price, without its label, as designed.
<!-- SECTION:NOTES:END -->
