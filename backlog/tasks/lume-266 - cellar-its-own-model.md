---
id: LUME-266
title: 'cellar: its own model'
status: To Do
assignee: []
created_date: '2026-12-17T16:37:33Z'
labels:
  - console
dependencies:
  - LUME-265
type: chore
project: lume-console
ordinal: 215000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/feature-models

The second of three (LUME-265 gives identity and account their `model/`, LUME-267 has lint enforce the boundaries). cellar's `api/` re-exports the client's types (`Wine`, `Offer`, `NewWine = AddWineRequest`, `WineChange = ChangeWineRequest`), which nine of its components and pages use; its upload fields (`photo-field`, `sheet-field`) and its filters and form (`useSuggestions`) call `api/`'s hooks directly, which they keep doing, on `model/` types.

Its reads (the wines, a wine, the counts, the filters, the suggestions, the title, the languages) and its changes (adding, changing, publishing, unpublishing and removing a wine, its photo and its sheet) share `Wine` and its mapping, so they move together.

Not part of Cellar: Shared catalogue.

Built from lume-console `docs/patterns/features.md` and `docs/patterns/testing.md` (a hook's test); lume-cellar `docs/patterns/layout.md`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 cellar's `api/` hooks take and return cellar's `model/` types, mapped from the client's answers, and so does what its `index.ts` gives the routes and account
- [ ] #2 In cellar, the API client's types appear only in `api/`; components and pages take their types from `model/`
- [ ] #3 Every page behaves as before: the page tests and the end-to-end tests pass unchanged, and each hook's test checks what it maps
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
