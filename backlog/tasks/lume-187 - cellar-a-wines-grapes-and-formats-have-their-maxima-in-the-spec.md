---
id: LUME-187
title: 'cellar: a wine''s grapes and formats have their maxima in the spec'
status: To Do
assignee: []
created_date: '2026-12-10T21:21:58Z'
updated_date: '2026-12-11T12:10:59Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-144
type: feature
project: lume-api
ordinal: 119300
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Catalogue, A wine's page: change and remove.

The domain refuses an 11th grape (`cellar.grapes.too_many`, `{max: 10}`) and a 21st offer (`listing.offers.too_many`, `{max: 20}`), but the spec says neither: `grapes` and `offers` have no `maxItems` in the add and change requests. So the client has no constant for either, and Console's wine form writes 10 and 20 itself, against `forms.md`'s rule that every rule comes from the spec. Found during LUME-140, where the user agreed `TagsField` takes `max` from the page until the spec holds it.

"No grape twice, case and accents ignored" can't be said in the spec (`uniqueItems` is exact), so it stays a prop of `TagsField`. A new `maxItems` on a request field is a breaking change: the merge makes lume-api, and the api client, a new major.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 In the API client, an `AddWineBody` or `ChangeWineBody` with 11 grapes gives `cellar.grapes.too_many` before sending, and one with 21 offers gives `listing.offers.too_many`.
- [ ] #2 The API client exports both maxima as constants.
- [ ] #3 The API still refuses an 11th grape and a 21st offer with those codes.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
