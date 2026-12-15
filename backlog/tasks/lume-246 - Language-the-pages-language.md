---
id: LUME-246
title: 'Language: the page''s language'
status: To Do
assignee: []
created_date: '2026-12-15T00:45:10Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-241
type: feature
project: lume-cellar
ordinal: 204000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6 of Cellar: Shared catalogue, In the buyer's language.

Built from lume-cellar `patterns/language.md`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The language asked (`?lang=`, the `lume_lang` cookie, then `Accept-Language`) picks the page's among the seller's; `<html lang>` and the API's answers follow it; pages send `Vary: Accept-Language, Cookie`
- [ ] #2 Pages without a seller (not found, the error page) are in the language asked
- [ ] #3 `?lang=` for a language the seller lacks redirects 307 to the address without it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
