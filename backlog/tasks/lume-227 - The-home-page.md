---
id: LUME-227
title: The home page
status: To Do
assignee: []
created_date: '2026-12-15T00:44:19Z'
labels:
  - site
milestone: m-3
dependencies:
  - LUME-219
  - LUME-222
  - LUME-224
  - LUME-226
  - LUME-225
type: feature
project: lume-site
ordinal: 185000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

Built from lume-site `pages/home.md`, `pages/not-found.md`, `patterns/language.md` (`/` redirecting 302 by `Accept-Language` through `functions/index.ts`, with `Vary` and `no-store`). Designs: `#site-home`, `#site-not-found`.

Docs to update: doc-20, "Before the first customer": the texts are linked from lumeserve.com.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `/pt/` and `/en/` show what lume is, the contact address, and links to the four texts
- [ ] #2 `/` redirects 302 to `/en/` for a browser that prefers English, and to `/pt/` otherwise
- [ ] #3 Any other address answers 404, in both languages, and no page has `axe` violations
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
