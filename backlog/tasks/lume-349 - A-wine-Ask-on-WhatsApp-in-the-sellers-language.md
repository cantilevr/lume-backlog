---
id: LUME-349
title: 'A wine: Ask on WhatsApp in the seller''s language'
status: To Do
assignee: []
created_date: '2026-12-22T19:17:04Z'
labels:
  - cellar
milestone: m-5
dependencies:
  - LUME-348
type: feature
project: lume-cellar
ordinal: 293000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The question goes to the seller, so it names the wine as the seller does, as the cart's message does.

Built from `pages/wine.md` (Calls: a second `getWine` in the seller's main language; "Ask on WhatsApp").

- lume-cellar's `docs/README.md`, the Milestones section's first paragraph: drops "'Ask on WhatsApp' names the wine in the page's language".

Docs to update: doc-4, "Where it's used": lume-cellar's row: "Ask on WhatsApp" in the seller's language.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 "Ask on WhatsApp" names the wine as the seller's main language has it, whatever the page's
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
