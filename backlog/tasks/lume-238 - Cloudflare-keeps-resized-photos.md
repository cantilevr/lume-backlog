---
id: LUME-238
title: Cloudflare keeps resized photos
status: Done
assignee: []
created_date: '2026-12-15T00:44:48Z'
updated_date: '2026-12-15T15:59:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-207
  - LUME-213
type: chore
project: lume-infra
ordinal: 196000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Shared catalogue, A seller's catalogue opens.

Built from lume-cellar `patterns/rendering.md` (images through `/_next/image`).

Docs to update: doc-5, Edge: the `/_next/image` cache rule.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Resized photos, `/_next/image` on `cellar.lumeserve.com`, are cached at Cloudflare for 30 days
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- In `terraform/cloudflare.tf`, add a zone ruleset `lume-cache` in the `http_request_cache_settings` phase (a zone holds one ruleset per phase, so it's the zone's only cache ruleset and a new cache rule is a new rule there), next to `lume-redirects`. Its one rule matches `http.host eq "cellar.lumeserve.com" and http.request.uri.path eq "/_next/image"` and sets `cache = true`, since Cloudflare doesn't cache a path with no file extension by default. Its edge TTL is `override_origin`, 30 days (2,592,000 s), for 2xx only: `status_code_ttl` marks 300–599 as no-store (`-1`), so an error or a 404 is never kept. Browser TTL stays at its default (the origin's header). The cache key stays the default, so `url`, `w` and `q` in the query string each get their own entry.
- Update the README: the `CLOUDFLARE_API_TOKEN` row in Credentials (Cache Rules, edit, on `lumeserve.com`); the Layout row for `terraform/` (cache rules); and a short section on the cache rule after the site's redirect rules.
- Check the plan: one `cloudflare_ruleset` created, nothing else changed.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Decided with the user: the rule sets the 30 days (`override_origin`, 2xx only) instead of following Next.js's `Cache-Control`, so the edge TTL doesn't change with lume-cellar's configuration.
- The no-store range is 400–599, not 300–599: a 304 from revalidating a stale photo keeps the photo's own TTL. Found in review.
- "Up to 30 days": the edge TTL is how long a copy stays fresh; Cloudflare evicts a photo seldom asked for sooner. Found in review.
- Before landing: LUME-207 records that the CI token gained Cache Rules edit on `lumeserve.com`, unverified; without it, the apply on `main` fails with a 403 creating `lume-cache`.
- lume-cellar's `next.config.ts` doesn't yet set `minimumCacheTTL` or `images`; that's lume-cellar's own tasks, from `patterns/rendering.md`.
- The README's section on it went into "lume-cellar's configuration", next to Next.js's own image cache on the pod.
- The plan shows `cloudflare_ruleset.cache` created; everything else in it is the milestone's other tasks, not yet on `main`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/45
<!-- SECTION:FINAL_SUMMARY:END -->
