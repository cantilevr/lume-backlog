---
id: LUME-188
title: 'Add a wine: grapes and formats take their maxima from the API client'
status: Done
assignee: []
created_date: '2026-12-11T12:10:59Z'
updated_date: '2026-12-11T15:32:00Z'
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
- [x] #1 The wine form takes its grape and format maxima from the API client: Console writes neither 10 nor 20.
- [x] #2 Adding an 11th grape or a 21st format is refused with the same message as before.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Bump `@cantilevr/lume-api-client` from 3.2.0 to 4.0.0, the major LUME-187 released. It exposes `schemas.addWineBodyGrapesMax`, `schemas.addWineBodyOffersMax`, `schemas.changeWineBodyGrapesMax` and `schemas.changeWineBodyOffersMax`. Its only other change is the new publish and unpublish calls, so nothing in Console breaks.
- `api/use-add-wine.ts` exports `addWineMaxima` (`{grapes, formats}`) next to `addWineSchema`, and `api/use-change-wine.ts` exports `changeWineMaxima` next to `changeWineSchema`. Components reach the client only through `api/` (`features.md`).
- `WineForm` takes a `maxima` prop and drops its own `maxGrapes = 10` and `maxFormats = 20`. Add a wine passes `addWineMaxima` and the wine's page passes `changeWineMaxima`, the same way each passes its schema to `useLumeForm`.
- Tests: `wine-form.test.tsx` already checks "Up to 10 grapes." and "Up to 20 formats." through Add a wine, and those tests stay as they are. No new test: what the page decides (which request's maxima) can't be told apart while both are 10 and 20, and the type checker refuses a page that passes none.
- Docs: `add-wine.md` says where each page's maxima come from.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: each page passes its own request's maxima, rather than one shared constant.
- The client's constants sit under its `schemas` namespace, like `schemas.AddWineBody`, not at its top level.
- Review: a wine-page test of the grape limit was dropped, since the limit's state is `TagsField`'s and the test passed with either request's maxima; `wine.md` keeps pointing at `add-wine.md`, which names `changeWineMaxima`.
- The 4.0.0 client was published by lume-api's release run for LUME-187 while this task started.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/48
<!-- SECTION:FINAL_SUMMARY:END -->
