---
id: LUME-235
title: 'The seller''s pages: header and footer'
status: To Do
assignee: []
created_date: '2026-12-15T00:44:40Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-217
  - LUME-227
  - LUME-233
type: feature
project: lume-cellar
ordinal: 193000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Shared catalogue, A seller's catalogue opens.

Built from lume-cellar `patterns/layout.md` (header, footer, its links to `https://lumeserve.com/pt/` or `/en/` and `/pt/privacy` or `/en/privacy`), `patterns/rendering.md`, `pages/catalogue.md`. Designs: `#catalogue`, `#catalogue-no-logo`.

Installs the client at the version with "cellar: get a seller". Until the language task, pages are in the seller's main language.

Docs to update: doc-4, "Where it's used": lume-cellar's row.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A seller's address shows the header, with their logo or initials and name, and the footer: "Made with lume", "Privacy" and the notice on minors, linking lumeserve.com
- [ ] #2 Pages are in the seller's main language and send `Cache-Control: private, no-store`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
