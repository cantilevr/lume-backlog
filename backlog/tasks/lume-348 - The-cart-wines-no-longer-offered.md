---
id: LUME-348
title: 'The cart: wines no longer offered'
status: Done
assignee: []
created_date: '2026-12-22T19:17:01Z'
updated_date: '2026-12-23T02:45:00Z'
labels:
  - cellar
milestone: m-5
dependencies:
  - LUME-347
type: feature
project: lume-cellar
ordinal: 292000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A wine the seller unpublished, or a format they took away, leaves the cart, and the buyer is told.

Built from `patterns/cart.md` (gone lines leave the cookie at the next change), `pages/cart.md` (Some dropped, All gone). Designs: `#cart-dropped`, `#cart-all-gone`. The rewrite itself is LUME-339's.

Docs to update: doc-4, "Where it's used": lume-cellar's row: wines no longer offered leave the cart, saying so.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 When a wine is unpublished or a format no longer offered, the cart says "Some wines are no longer available and were removed from your cart." until its next change, after which the notice is gone
- [x] #2 When every line is gone, the notice shows above the empty state
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `model/cart.ts`: `cartOf` gives the cart `dropped`, true when the cookie holds a line whose wine or format the API no longer offers. Every action but `emptyCart` already writes the cookie without the gone lines, and `emptyCart` deletes it, so the notice goes at the next change without more code.
- `ui/`: shadcn's `Alert`, added with its CLI, and a `Notice` on it: lucide's `CircleAlert` and a line, as the designs `#cart-dropped` and `#cart-all-gone` have it.
- `CartPage`: the notice above the lines, in `CartLayout`'s column, or above the empty state when every line is gone (`EmptyState` takes a notice above it, the design's 12px gap).
- `dropped` in both messages files.
- Tests: the page with a gone wine and a gone format shows the notice above the lines; with every line gone, above the empty state; with the cookie as an action rewrites it, no notice; `cartOf`'s `dropped`. End to end: a wine unpublished after it was added, the notice, then gone after a change.
- Docs: `patterns/layout.md`'s `ui/` table (`Notice`, `EmptyState`'s notice), `pages/cart.md`'s "Made of", `patterns/testing.md`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `dropped` compares the cookie's lines, already merged by `linesOf`, with the lines offered, so two cookie lines for one format don't count as a gone one.
- shadcn's `alert.tsx` is kept to `Alert` and `AlertDescription`, the parts used.
- Next.js's route announcer is a `role="alert"` too, so the e2e tests find the notice by its text; the page tests, without the announcer, find it by its role.
- Review: with a notice, `EmptyState`'s wrapper is `flex-1`, so the all-gone box reaches the footer as the plain empty cart's does; the design's frame doesn't settle the height. `patterns/cart.md` now says an action that changes nothing, as an Add to a line at 99, leaves the gone lines, and the note stays.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/44
<!-- SECTION:FINAL_SUMMARY:END -->
