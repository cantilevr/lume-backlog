---
id: LUME-225
title: The data processing agreement
status: To Do
assignee: []
created_date: '2026-12-15T00:44:13Z'
labels:
  - site
milestone: m-3
dependencies:
  - LUME-219
  - LUME-223
type: feature
project: lume-site
ordinal: 183000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

Built from lume-site `pages/data-processing-agreement.md`, `patterns/texts.md`, doc-20. Designs: `#site-text`.

A breach is told to the customer within 48 hours of lume learning of it (GDPR art. 33(2)). A new service is announced by email 30 days before it's used, and the customer may end the contract if they object (art. 28(2)).

Docs to update: doc-20, "Before the first customer": the DPA is done, at its addresses.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `/pt/data-processing-agreement` and `/en/data-processing-agreement` set lume as processor of what customers hold about others, with the services it uses (linking the list), its security, and breaches told within 48 hours
- [ ] #2 They say a new service is announced 30 days before it's used, and that the data is deleted or returned when the customer leaves
- [ ] #3 The English page says the Portuguese text prevails, and each shows the date it last changed
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
