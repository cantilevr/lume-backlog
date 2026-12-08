---
id: LUME-158
title: 'cellar: suggestions'
status: To Do
assignee: []
created_date: '2026-12-08T15:26:30Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-157
type: feature
project: lume-api
ordinal: 133000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6 of Cellar: Catalogue, Finding wines.

Built from `use-cases/suggest.md`. Builds `Suggest`, `SuggestionsResponse` and `WineReader.suggest`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `GET .../cellar/suggestions?field=producer&prefix=quin` answers the account's producers starting with it, ignoring case and accents, at most 10. Regions and grapes work the same way.
- [ ] #2 It needs `cellar:wines:list`. An unknown `?field=` is 400 `request.field.malformed`.
- [ ] #3 A blank prefix, or one over 120 characters, answers nothing, and `%`, `_` and `\` match as themselves.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
