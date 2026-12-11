---
id: LUME-188
title: 'Add a wine: grapes and formats take their maxima from the API client'
status: In Progress
assignee: []
created_date: '2026-12-11T12:10:59Z'
updated_date: '2026-12-11T15:09:00Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-187
type: chore
project: lume-console
ordinal: 119600
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Catalogue, A wine's page: change and remove.

`wine-form.tsx` writes `maxGrapes = 10` and `maxFormats = 20` itself, because the spec did not hold them before LUME-187. Now the API client exports both, so the form takes them from it and Console writes no limit of its own, as `forms.md` says every rule comes from the spec.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The wine form takes its grape and format maxima from the API client: Console writes neither 10 nor 20.
- [ ] #2 Adding an 11th grape or a 21st format is refused with the same message as before.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Bump `@cantilevr/lume-api-client` from 3.2.0 to 4.0.0, the major LUME-187 released. It exports `addWineBodyGrapesMax`, `addWineBodyOffersMax`, `changeWineBodyGrapesMax` and `changeWineBodyOffersMax`. Its only other change is the new publish and unpublish calls, so nothing in Console breaks.
- `api/use-add-wine.ts` exports `addWineMaxima` (`{grapes, formats}`) next to `addWineSchema`, and `api/use-change-wine.ts` exports `changeWineMaxima` next to `changeWineSchema`. Components reach the client only through `api/` (`features.md`).
- `WineForm` takes a `maxima` prop and drops its own `maxGrapes = 10` and `maxFormats = 20`. Add a wine passes `addWineMaxima` and the wine's page passes `changeWineMaxima`, the same way each passes its schema to `useLumeForm`.
- Tests: `wine-form.test.tsx` already checks "Up to 10 grapes." and "Up to 20 formats." through Add a wine, and those tests stay as they are. Add one check of the grape limit through the wine's page, so each page is shown to pass its own maxima.
- Docs: `forms.md` and the page docs already say the limits come from the spec. Update `wine.md` and `add-wine.md` if they describe the `WineForm` props.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: each page passes its own request's maxima, rather than one shared constant.
<!-- SECTION:NOTES:END -->
