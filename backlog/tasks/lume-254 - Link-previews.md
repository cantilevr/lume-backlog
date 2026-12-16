---
id: LUME-254
title: Link previews
status: In Progress
assignee: []
created_date: '2026-12-15T00:45:31Z'
updated_date: '2026-12-16T18:51:00Z'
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
- [ ] #1 A catalogue and a wine carry `og:` tags that chat apps read
- [ ] #2 A wine's preview is a 1200 x 630 PNG from its photo, or the seller's logo; the catalogue's is from the logo; a WebP photo or logo works too
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/patterns/search.md` (Link previews), with three points agreed with the user before building: a wine with neither a photo nor a logo has no `og:image`, as a catalogue without a logo hasn't; every photo and logo goes through `sharp`, shrunk to fit 1200 × 630 and turned into PNG, not only WebP; and `ogWine`'s `{size}` is the format's size as `OfferRow` writes it, a case as "Case of 6 x 750 ml", without the seller's label.

- **The tags.** The catalogue's and the wine's `generateMetadata` add `openGraph`: `type: website`, `url` the canonical address from `alternatesOf`, the title (the seller's name; the producer, name and vintage) and the description (`ogCatalogue`; `ogWine` or `ogWineNoRegion` from the cheapest format, its price and size). `images: []` when there's no image to draw (a catalogue without a logo; a wine without a photo or a logo), which keeps the segment's `opengraph-image` out of the tags.
- **The images.** `app/[address]/(shop)/opengraph-image.tsx` (the logo) and `app/[address]/(shop)/[wineId]/opengraph-image.tsx` (the photo, or the logo): `size` 1200 × 630, `contentType` `image/png`; a 404 when there's no seller, no wine or nothing to draw. Rendered on request, as pages are, since their calls are uncached.
- **Drawing.** A function in `platform/` fetches the photo or logo (uncached), converts it with `sharp` (`fit: inside` 1200 × 630, PNG), and returns `ImageResponse` of a `ui/` component: the image fitted whole, centred on `lume-tokens`' muted background; an image that can't be fetched or read draws the background alone. `sharp` becomes a direct dependency, at the version Next.js already brings, so the app can import it; `standalone` traces it.
- **Words.** `ogCatalogue` in `catalogue`'s messages, `ogWine` and `ogWineNoRegion` in `wine`'s, in Portuguese and English. The format's size moves out of `OfferRow` into one function both use.
- **Tests.** Page tests: each page's `openGraph`, with and without a region, the cheapest format, a case, and `images: []` for the cases without an image. The image routes, in Vitest under Node, with MSW answering the API and `files.lumeserve.com`: a 1200 × 630 PNG from a JPEG, a PNG and a WebP photo, from the logo when there's no photo, the background alone for a photo that can't be read, and the 404s. End to end: the built pages' `og:` tags in their HTML.
- **Docs.** `patterns/search.md` (all images through `sharp`; no image means no `og:image`; the size), `patterns/layout.md` (the new files), `patterns/testing.md`, `pages/catalogue.md` and `pages/wine.md` (their previews).
<!-- SECTION:PLAN:END -->
