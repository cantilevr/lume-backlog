---
id: LUME-349
title: 'A wine: Ask on WhatsApp in the seller''s language'
status: Done
assignee: []
created_date: '2026-12-22T19:17:04Z'
updated_date: '2026-12-23T02:56:00Z'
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
- [x] #1 "Ask on WhatsApp" names the wine as the seller's main language has it, whatever the page's
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- The wine's route reads the wine a second time, with `getWine`, in the seller's main language, alongside the page's, and gives that one to `askLink`; when the page is in the seller's language, the page's read is shared, as the cart's route shares its cart. A wine the second read doesn't find is a 404, as the page's own read would be.
- Read only for a seller with WhatsApp: without it there's no "Ask on WhatsApp" to read it for.
- `askLink` already writes the message in the seller's language; it's given the seller's wine.
- Tests: `test/app/wine.test.tsx`, "Ask on WhatsApp": a page in the other language names the wine as the seller's read has it, both ways; one read on a page in the seller's language, and for a seller without WhatsApp; the 404.
- Docs: `docs/README.md`'s Milestones paragraph drops "Until then 'Ask on WhatsApp' names the wine in the page's language"; `pages/wine.md`'s Calls row (only with WhatsApp) and "Ask on WhatsApp" (the 404); `patterns/testing.md` names the tests.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The page's read is shared explicitly rather than left to React's `cache`: `cache` doesn't dedupe outside a Server Components render, as in the page tests, and the cart's route does the same.
- Review: a wine unpublished between the two reads was first shown without "Ask on WhatsApp"; it's now a 404, the page's "No longer published" state, which the page's own read would answer a moment later.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/45
<!-- SECTION:FINAL_SUMMARY:END -->
