---
id: LUME-337
title: The privacy policy lists the cart's cookie
status: Done
assignee: []
created_date: '2026-12-22T19:16:28Z'
updated_date: '2026-12-22T19:34:00Z'
labels:
  - site
milestone: m-5
dependencies: []
type: feature
project: lume-site
ordinal: 281000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The cart keeps its lines in a cookie, `lume_cart`, which the published privacy policy doesn't list yet; doc-20 already does.

Built from lume-site `pages/privacy.md` (What's kept on your device): `lume_cart`, a cookie for one seller's catalogue on `cellar.lumeserve.com`, 30 days from its last change, the cart being filled in.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The privacy policy's device table lists `lume_cart`, in Portuguese and English, with a new updated date
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Add a `lume_cart` row to the device table in `src/content/legal/{pt,en}/privacy.md`, after `lume_lang` and before the place in the catalogue, as `docs/pages/privacy.md` already lists it: a catalogue cookie for one seller's catalogue on cellar.lumeserve.com, 30 days from its last change, keeping the cart you're filling in.
- Move `updated` to 2026-12-22 in both languages.
- Extend `e2e/privacy.spec.ts`'s device-table test with the new row and its 30 days.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The integration branch `cellar/cart` didn't exist in lume-site yet; created from `main` and pushed.
- Wording follows doc-20's `lume_cart` row and lume-cellar's cart pattern (`Path=/{address}`, so one seller's catalogue). The English "Where" cell is shaped like the Portuguese one: "A cookie for one seller's catalogue, on cellar.lumeserve.com".
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-site/pull/17
<!-- SECTION:FINAL_SUMMARY:END -->
