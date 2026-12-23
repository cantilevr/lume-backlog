---
id: LUME-349
title: 'A wine: Ask on WhatsApp in the seller''s language'
status: In Progress
assignee: []
created_date: '2026-12-22T19:17:04Z'
updated_date: '2026-12-23T02:46:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- The wine's route reads the wine a second time, with `getWine`, in the seller's main language, alongside the page's, and gives that one to `askLink`; when the two languages are the same, React's `cache` answers both from one call. As the cart's route does, a wine the second read doesn't find is a 404.
- Read only for a seller with WhatsApp: without it there's no "Ask on WhatsApp" to read it for.
- `askLink` already writes the message in the seller's language; it's given the seller's wine.
- Tests: `test/app/wine.test.tsx`, "Ask on WhatsApp": an English page of a Portuguese seller names the wine as the Portuguese read has it, the message wholly in Portuguese; the wine asked once more in the seller's language, and only once when the page is in it.
- Docs: `docs/README.md`'s Milestones paragraph drops "Until then 'Ask on WhatsApp' names the wine in the page's language"; `patterns/testing.md` names the test.
<!-- SECTION:PLAN:END -->
