---
id: LUME-327
title: 'Wines: "You already have this wine"'
status: In Progress
assignee: []
created_date: '2026-12-18T23:02:00Z'
updated_date: '2026-12-21T15:37:00Z'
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
- [ ] #1 On Add a wine and a wine's page, `cellar.wine.duplicate` shows "You already have this wine." above Save, with "Open it" opening the other wine; the form keeps its values
- [ ] #2 An end-to-end test adds the same wine twice and opens the first from the alert
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `useLumeForm` takes a `linkFor(refusal)` option (`forms.md`, "A refusal not tied to a field"): for a refusal that becomes `FormAlert`'s failure, it answers a link element (its text and address) or nothing; the failure carries it as `link`.
- `FormAlert` hands the link to `FailureAlert`, which draws it after the sentence, as in `#add-wine-duplicate`: inline, underlined, in the foreground colour. The reference footer stays under it.
- `features/cellar` gets `duplicateWineLink(accountId)`: for `cellar.wine.duplicate`, a `Link` "Open it" to `/accounts/{accountId}/cellar/wines/{params.wine}`. Add a wine and the wine's page both pass it to `useLumeForm`.
- Messages: `cellar.wine.duplicate` and `openDuplicate`, in English and Portuguese (`add-wine.md`).
- Bump `@cantilevr/lume-api-client` to the version with "cellar: a duplicate wine is refused" (LUME-326, lume-api#142, once released).
- Tests: `use-lume-form` (the link on a refusal, none when `linkFor` answers nothing), `failure-alert`/`form-alert` (the link after the sentence), both pages' tests (the refusal shows the sentence and "Open it" to the other wine, the form keeps its values), and an end-to-end test that adds the same wine twice through Add a wine and opens the first from the alert.
- Docs: `testing.md`'s end-to-end list, `features.md`'s `FailureAlert` row, and `forms.md` where the option is described.
<!-- SECTION:PLAN:END -->
