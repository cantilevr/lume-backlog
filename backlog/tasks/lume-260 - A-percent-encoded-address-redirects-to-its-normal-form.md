---
id: LUME-260
title: A percent-encoded address redirects to its normal form
status: To Do
assignee: []
created_date: '2026-12-16T13:07:41Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-242
type: bug
project: lume-cellar
ordinal: 200500
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The proxy reads a seller's address from the path as typed, while Next.js decodes it into `params`. So a percent-encoded address, such as `/casa%2Dferreira/<wineId>`, loads the seller but gets no `x-lume-address` header: the page comes out in the language asked, not the seller's (lume-cellar `patterns/language.md`), and a wine's not-found page links "See the catalogue" to `/null`. Found in review of LUME-242.

Each page has one address, as the proxy already ensures for an address in another case (`/Quinta-X` redirects 308 to `/quinta-x`); an encoded one joins that rule.

Built from lume-cellar `patterns/layout.md` (the proxy), `patterns/language.md`, `patterns/search.md` (canonical forms), `pages/not-found.md`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An address with percent-encoded characters redirects 308 to its decoded form, keeping the rest of the path and the query: `/casa%2Dferreira/x?lang=en` goes to `/casa-ferreira/x?lang=en`
- [ ] #2 An address with both capitals and encoding reaches its normal form in one redirect: `/Casa%2DFerreira` goes to `/casa-ferreira`
- [ ] #3 A first segment whose encoding is not valid, such as `/%E0`, answers 404 "Page not found", not a 500
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
