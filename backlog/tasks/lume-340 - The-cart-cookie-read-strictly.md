---
id: LUME-340
title: The cart cookie, read strictly
status: Done
assignee: []
created_date: '2026-12-22T19:16:37Z'
updated_date: '2026-12-22T23:48:00Z'
labels:
  - cellar
milestone: m-5
dependencies:
  - LUME-339
type: feature
project: lume-cellar
ordinal: 284000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The cookie comes from the browser: a damaged or edited one must never break a seller's pages.

Built from `patterns/cart.md` (the cookie is read strictly). LUME-339 reads only a cookie it wrote; this task reads any.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A cart cookie that can't be read, or breaks a rule of `patterns/cart.md` (a wine id that isn't a UUID, a size or units that aren't whole numbers above zero, a quantity outside 1 to 99, more than 20 lines), is an empty cart, and the next Add replaces it
- [x] #2 Two lines for the same format are one, their quantities summed up to 99
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `patterns/cart.md` ("The cookie is read strictly") and `patterns/testing.md` (the cart's logic).

- **`features/cart/model/cart.ts`:** `linesOf` reads any value, not only one this app wrote. Each line must be exactly `wine.ml.units.quantity`: the wine's id 22 base64url characters that decode to 16 bytes and encode back to the same 22 (so only one spelling of each id is read); the millilitres and the units digits only, no leading zero, above zero and safe integers; the quantity 1 to 99. No empty line (`a~~b`, a trailing `~`), no extra field, at most 20 lines in the value. Any failure is an empty cart, as a whole.
- Then two lines for the same wine and format are merged into the first one's place, their quantities summed up to 99.
- `addToCart` needs no change: it already reads the cookie through `linesOf`, so a broken cookie is an empty cart and its Add writes the new line alone, replacing it.
- **Tests:** `test/features/cart/cart.test.ts`, each rule broken in turn, and the merge; `test/features/cart/add-to-cart.test.ts`, an Add over a broken cookie writes only its line.
- **Docs:** `cart.md`'s "The cookie is read strictly" adds the rules below that it didn't spell out. `testing.md`'s cart logic row adds reading the cookie strictly.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: the reader is stricter than `cart.md` said, with one spelling per id, digits with no leading zero, and safe integers. `cart.md` now says so, along with the 20 lines counted before merging.

- "20 lines at most" is counted on the cookie's value as written, before two lines for the same format are merged: a value of 21 lines is an empty cart even if two of them would merge.
- An id must be 22 base64url characters that encode back to themselves. The 22nd character has 4 bits left over, and a decoder ignores them. Without this check, 16 different spellings would read as the same wine.
- The numbers are read by pattern (digits, no leading zero), not by `Number`. `Number` accepts `7e2`, `0x6`, ` 6` and `""`. Millilitres and units must also be safe integers.
- `added` and the merge share `addedTo`, the sum up to 99 in the line's place.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/35
<!-- SECTION:FINAL_SUMMARY:END -->
