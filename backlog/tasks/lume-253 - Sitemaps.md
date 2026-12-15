---
id: LUME-253
title: Sitemaps
status: To Do
assignee: []
created_date: '2026-12-15T00:45:28Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-251
  - LUME-252
type: feature
project: lume-cellar
ordinal: 211000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 8 of Cellar: Shared catalogue, Found and previewed.

Built from lume-cellar `patterns/search.md` (sitemaps, robots.txt).

Bumps the client to the version with "cellar: list the sellers".

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Each seller's sitemap lists the catalogue and every published wine, with alternates for two languages
- [ ] #2 `/sitemap.xml` lists every seller with a published wine, cached for an hour; robots.txt allows everything and names it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
