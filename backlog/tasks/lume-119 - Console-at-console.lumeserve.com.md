---
id: LUME-119
title: Console at console.lumeserve.com
status: Done
assignee: []
created_date: '2026-12-08T15:24:54Z'
updated_date: '2026-12-09T00:07:00Z'
labels:
  - console
milestone: m-1
dependencies: []
type: chore
project: lume-infra
ordinal: 94000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Catalogue, Console at console.lumeserve.com.

Built from lume-infra's docs README (SSL, CORS, Pages) and doc-5.

Docs to update: doc-5 (Console hosting, Edge).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 console.lumeserve.com serves Console's build from Cloudflare Pages, beside app.lumeserve.com, once lume-infra's `main` is fast-forwarded after this task.
- [x] #2 R2's CORS rule allows uploads from console.lumeserve.com too.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
In `terraform/cloudflare.tf`:

- Console's custom domains become one set, `local.console_domains`: `app.lumeserve.com` and `console.lumeserve.com`. The Pages domain and its proxied CNAME are made for each, and `moved` blocks carry the existing `app` resources to their new addresses, so they are not recreated.
- The files bucket's CORS rule allows every address in that set.

`app.lumeserve.com` stays until LUME-121, which only takes it out of the set. Production's `lume-api` values are not touched here (LUME-121).

In `docs/README.md`: the zone's SSL row, Files (CORS) and Console (custom domains) name both addresses.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The domains are one set with `for_each`, rather than a second pair of resources, so LUME-121 retires `app.lumeserve.com` by removing it from the set, and CORS follows from the same list.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/37
<!-- SECTION:FINAL_SUMMARY:END -->
