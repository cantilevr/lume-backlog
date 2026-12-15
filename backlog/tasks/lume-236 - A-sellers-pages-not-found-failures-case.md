---
id: LUME-236
title: 'A seller''s pages: not found, failures, case'
status: To Do
assignee: []
created_date: '2026-12-15T00:44:43Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-235
type: feature
project: lume-cellar
ordinal: 194000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Shared catalogue, A seller's catalogue opens.

Built from lume-cellar `pages/not-found.md`, `patterns/rendering.md` (the API's timeout and failures). Designs: `#catalogue-not-found`, `#error`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An unknown address, or a seller with Cellar off, answers 404 "This catalogue doesn't exist" with noindex, with no `axe` violations
- [ ] #2 No answer from the API within 10 seconds, a 5xx or a 429 shows the error page
- [ ] #3 An address in another case redirects 308 to its lowercase form
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
