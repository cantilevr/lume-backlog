---
id: LUME-216
title: Headers and "Page not found"
status: To Do
assignee: []
created_date: '2026-12-15T00:43:44Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-214
  - LUME-215
type: feature
project: lume-cellar
ordinal: 174000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Shared catalogue, lume-cellar deploys, empty.

Built from lume-cellar `docs/conventions.md` (Headers), `pages/not-found.md`, `patterns/rendering.md`. Designs: `#page-not-found`.

Until the language task, a page without a seller is in `Accept-Language`'s language.

Docs to update: doc-20, the buyers row: lume-cellar's logs hold no IP.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every answer carries a Content-Security-Policy with a nonce new on each request, and the Referrer-Policy, X-Content-Type-Options and Permissions-Policy that conventions.md names
- [ ] #2 `/`, and any address that isn't a catalogue, answers 404 "Page not found" with noindex, in `Accept-Language`'s language
- [ ] #3 "Page not found" has no `axe` violations
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
