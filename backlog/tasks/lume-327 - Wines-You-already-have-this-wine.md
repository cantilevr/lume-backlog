---
id: LUME-327
title: 'Wines: "You already have this wine"'
status: Done
assignee: []
created_date: '2026-12-18T23:02:00Z'
updated_date: '2026-12-21T16:12:00Z'
labels:
  - cellar
  - console
milestone: m-4
dependencies:
  - LUME-326
type: feature
project: lume-console
ordinal: 272000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 5 of Cellar: Agents, A duplicate wine is refused, in Console and from an agent.

Built from lume-console `pages/add-wine.md`, `pages/wine.md` (the duplicate alert), `patterns/forms.md`
(`linkFor`). Designs: `#add-wine-duplicate`, `#wine-duplicate`.

Bumps the client to the version with "cellar: a duplicate wine is refused".

This task closes the slice. Once the slice lands with the "land milestone" workflow, `deliver` off
(doc-6), check, in production: adding a wine the test account has is
refused, and "Open it" opens it.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 On Add a wine and a wine's page, `cellar.wine.duplicate` shows "You already have this wine." above Save, with "Open it" opening the other wine; the form keeps its values
- [x] #2 An end-to-end test adds the same wine twice and opens the first from the alert
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `useLumeForm` takes a `linkFor(refusal)` option (`forms.md`, "A refusal not tied to a field"): for a refusal that becomes `FormAlert`'s failure, it answers a link element (its text and address) or nothing; the failure carries it as `link`.
- `FormAlert` hands the link to `FailureAlert`, which draws it after the sentence, as in `#add-wine-duplicate`: inline, underlined, in the foreground colour. The reference footer stays under it.
- `features/cellar` gets `linkToDuplicate(accountId, text)`, in `wine-form.tsx`: for `cellar.wine.duplicate`, a `Link` to `/accounts/{accountId}/cellar/wines/{params.wine}`. Add a wine and the wine's page both pass it to `useLumeForm`, with "Open it".
- Messages: `cellar.wine.duplicate` and `openDuplicate`, in English and Portuguese (`add-wine.md`).
- Bump `@cantilevr/lume-api-client` to the version with "cellar: a duplicate wine is refused" (LUME-326, lume-api#142).
- Tests: `use-lume-form` (the link on a refusal, none when `linkFor` answers nothing), `failure-alert` and `form-alert` (the link after the sentence), both pages' tests, and an end-to-end test that adds the same wine twice through Add a wine and opens the first from the alert.
- Docs: `testing.md`'s end-to-end list and `features.md`'s `FailureAlert` row.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The client is bumped to 4.28.0, released from LUME-326 (lume-api#142), which lists `cellar.wine.duplicate`; the completeness test now covers its sentences. Its `params` stay untyped, so `linkToDuplicate` reads `params.wine` as a string.
- Review: "Open it" on a wine's page goes to the same route with another `wineId`, which TanStack Router doesn't remount, so the form kept the first wine's values, version and alert. `WinePage` now keys `WineEditor` by the wine, tested by "opens the other wine's own form from the alert"; `wine.md` says so.
- Review: `forms.md` said `linkFor(failure)` answers the link's text and address; agreed with the user to keep the code (it takes the refusal and answers the app's own `Link`, as links are passed elsewhere) and change `forms.md`, which now also lists it among `useLumeForm`'s options.
- "Open it" is an ordinary move away from a form with changes, so it asks "Discard your changes?" first (`forms.md`, "Leaving with unsaved changes"); the end-to-end test confirms Discard.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/86
<!-- SECTION:FINAL_SUMMARY:END -->
