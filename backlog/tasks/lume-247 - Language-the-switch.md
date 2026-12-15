---
id: LUME-247
title: 'Language: the switch'
status: To Do
assignee: []
created_date: '2026-12-15T00:45:12Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-246
type: feature
project: lume-cellar
ordinal: 205000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6 of Cellar: Shared catalogue, In the buyer's language.

Built from lume-cellar `patterns/language.md`, `patterns/layout.md` (the header). Designs: `#catalogue`, `#catalogue-one-language`, `#shop-wine-one-language`.

This task closes the slice. Check, in production: a two-language seller switches to English.

Docs to update: doc-4, "Where it's used": lume-cellar's row.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 With two languages, PT and EN show in the header, and a choice is kept for 6 months; with one, there's no switch
- [ ] #2 Links carry `?lang=` when the page isn't in the seller's main language
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
