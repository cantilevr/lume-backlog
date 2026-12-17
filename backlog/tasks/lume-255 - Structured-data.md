---
id: LUME-255
title: Structured data
status: Done
assignee: []
created_date: '2026-12-15T00:45:34Z'
updated_date: '2026-12-17T05:44:00Z'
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
- [x] #1 A wine's page carries schema.org `Product` with an `Offer` per format, its price in euros, without availability, and it passes a structured data validator
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `patterns/search.md` (Structured data).

- `wine`'s `productOf`, in `model/structured-data.ts`: a wine's schema.org `Product` as JSON-LD:
  - `name`: the full name (producer, name, vintage), as the title has it.
  - `brand`: a `Brand` named after the producer.
  - `image`: the photo's address; left out when the wine has no photo (not the seller's logo).
  - `offers`: an `Offer` per format, with `price` in euros (`"18.50"`) and `priceCurrency` `EUR`. The bottles in the format are its `eligibleQuantity` (a `QuantitativeValue`, unitCode `H87`), and the bottle's volume is `itemOffered`'s `size` (a `QuantitativeValue` in `MLT`). No `availability`.
- `ui/`'s `StructuredData`: a `<script type="application/ld+json">` with `<` escaped as `<`, as Next.js's JSON-LD guide says to do. It lives in `ui/` because only `ui/` writes HTML. The wine's page renders it.
- Tests: a page test with MSW checks the JSON-LD for a full wine (including a case format), a wine without a photo, and a name containing `</script>`.
- `patterns/search.md`, `layout.md`, `testing.md` and `pages/wine.md` are updated with what's built.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: no image without a photo; `name` is the full name; each offer carries its bottles and volume as above, with no name of its own; the validators are checked on staging.
- `productOf` went in `model/` rather than at the feature's root: it's a pure function on `Wine` and needs no translations, unlike `preview.ts`.
- The JSON-LD `<script>` carries no nonce. A data block isn't executed, so the CSP doesn't apply to it. `e2e/headers.spec.ts`'s "every script carries the nonce" check runs on `/`, not on a wine's page.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/25
<!-- SECTION:FINAL_SUMMARY:END -->
