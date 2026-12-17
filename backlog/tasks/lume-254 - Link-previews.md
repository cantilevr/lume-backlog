---
id: LUME-254
title: Link previews
status: Done
assignee: []
created_date: '2026-12-15T00:45:31Z'
updated_date: '2026-12-17T05:28:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-253
type: feature
project: lume-cellar
ordinal: 212000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 8 of Cellar: Shared catalogue, Found and previewed.

Built from lume-cellar `patterns/search.md` (previews: the catalogue's og:image is its logo, none without one; WebP converted to PNG with `sharp` before `ImageResponse`).

Docs to update: doc-4, "Where it's used": lume-cellar's row.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A catalogue and a wine carry `og:` tags that chat apps read
- [x] #2 A wine's preview is a 1200 x 630 PNG from its photo, or the seller's logo; the catalogue's is from the logo; a WebP photo or logo works too
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/patterns/search.md` (Link previews), with three points agreed with the user before building: a wine with neither a photo nor a logo has no `og:image`, as a catalogue without a logo hasn't; every photo and logo goes through `sharp`, shrunk to fit 1200 × 630 and turned into PNG, not only WebP; and `ogWine`'s `{size}` is the format's size as `OfferRow` writes it, a case as "Case of 6 x 750 ml", without the seller's label.

- **The tags.** The catalogue's and the wine's `generateMetadata` add `openGraph`: `type: website`, `url` the canonical address from `alternatesOf`, the title (the seller's name; the producer, name and vintage) and the description (`ogCatalogue`; `ogWine` or `ogWineNoRegion` from the cheapest format, its price and size). `images: []` when there's no image to draw (a catalogue without a logo; a wine without a photo or a logo), which keeps the segment's `opengraph-image` out of the tags.
- **The images.** `app/[address]/(shop)/opengraph-image.tsx` (the logo) and `app/[address]/(shop)/[wineId]/opengraph-image.tsx` (the photo, or the logo): `size` 1200 × 630, `contentType` `image/png`; a 404 when there's no seller, no wine or nothing to draw. Rendered on request, as pages are, since their calls are uncached.
- **Drawing.** `platform/preview/preview.ts` fetches the photo or logo (uncached, 10 seconds), shrinks it with `sharp` to fit 1200 × 630, and composites it at the centre of a `lume-tokens` muted canvas, written as a palette PNG. No `ImageResponse` (changed after review, with the user: it decoded twice and wrote 400–500 KB PNGs, over what WhatsApp is reported to take; sharp alone writes about 100 KB). An image that can't be fetched or read draws the background alone, answering 200, with an error line and a Sentry event (agreed with the user). `sharp` becomes a direct dependency, at the version Next.js already brings, so the app can import it; `standalone` traces it.
- **Words.** `ogCatalogue` in `catalogue`'s messages, `ogWine` and `ogWineNoRegion` in `wine`'s, in Portuguese and English. The format's size moves out of `OfferRow` into one function both use.
- **Tests.** Page tests: each page's `openGraph`, with and without a region, the cheapest format, a case, and `images: []` for the cases without an image. The image routes, in Vitest under Node, with MSW answering the API and `files.lumeserve.com`: a 1200 × 630 PNG from a JPEG, a PNG and a WebP photo, from the logo when there's no photo, the background alone for a photo that can't be read, and the 404s. End to end: the built pages' `og:` tags in their HTML.
- **Docs.** `patterns/search.md` (all images through `sharp`; no image means no `og:image`; the size), `patterns/layout.md` (the new files), `patterns/testing.md`, `pages/catalogue.md` and `pages/wine.md` (their previews).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Branched from `cellar/shared-catalogue` while LUME-253 (sitemaps, #23) is still open: the two touch different code; `docs/patterns/search.md` and `layout.md` may need a rebase once #23 merges.
- `openGraph.images: []` in `generateMetadata` keeps the segment's `opengraph-image` out of the tags (Next.js 16.5's precedence rules); checked in the built app: no `og:image` or `twitter:image` where there's nothing to draw, and both, absolute from `SITE_URL`, where there is.
- Next.js writes `twitter:` tags (`summary_large_image` with an image, `summary` without) from the same title, description and image; nothing of ours.
- A page that answers 404 (no seller, a missing wine) still names its segment's `opengraph-image`, which answers 404 too: Next.js doesn't use a 404 page's `generateMetadata`, yet still adds the segment's image file. Only dropping the file convention for Route Handlers would avoid it; the user chose to keep `opengraph-image.tsx`, and `search.md` says so.
- Review: a fresh reviewer, two rounds; every point settled. It also measured a 4010x6016 JPEG's preview at 67 KB, and a transparent logo composited on the muted background.
- The image routes answer 404 (no seller, an unpublished wine, nothing to draw) with a bare `Response`. Each one's address carries Next.js's hash, `/{address}/opengraph-image-<hash>?<hash>`; they're dynamic (`ƒ` in the build), as their calls are uncached, and answered with `Cache-Control: public, max-age=0, must-revalidate`.
- A photo is fetched with a 10-second timeout, as an API call has; a failed fetch or a file `sharp` can't read draws the muted background alone, as search.md says.
- `sharp` 0.35.6 is a direct dependency now (pnpm doesn't let the app import Next.js's optional one); `pnpm-workspace.yaml` already allows its build. The standalone server ran it in a local check.
- A wine's image reads the wine in the seller's main language: a photo is the same in every language.
- The format's size moved out of `OfferRow` into `wine`'s `components/offer-size.ts`, used by the row and the description; the cheapest format is `cheapestOfferOf` in `wine`'s model, the first on a tie.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/24
<!-- SECTION:FINAL_SUMMARY:END -->
