---
id: LUME-255
title: Structured data
status: To Do
assignee: []
created_date: '2026-12-15T00:45:34Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-254
type: feature
project: lume-cellar
ordinal: 213000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 8 of Cellar: Shared catalogue, Found and previewed.

Built from lume-cellar `patterns/search.md` (structured data).

This task closes the slice and the milestone. Check, in production: a wine's link pasted in WhatsApp shows its preview, and `/sitemap.xml` lists the seller.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A wine's page carries schema.org `Product` with an `Offer` per format, its price in euros, without availability, and it passes a structured data validator
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
