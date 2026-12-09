---
id: LUME-121
title: app.lumeserve.com retired
status: Done
assignee: []
created_date: '2026-12-08T15:24:58Z'
updated_date: '2026-12-09T00:54:00Z'
labels:
  - console
milestone: m-1
dependencies:
  - LUME-120
type: chore
project: lume-infra
ordinal: 96000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Catalogue, Console at console.lumeserve.com.

Built from lume-infra's docs README (SSL, CORS, Pages) and doc-5.

This task closes the slice. Check, in production: sign in from an email link at console.lumeserve.com and change the logo.

Docs to update: doc-5 (Edge).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Sign-in links and the API's CORS name console.lumeserve.com, through lume-api's production `values.yaml`.
- [x] #2 app.lumeserve.com answers nothing: its DNS record and its Pages domain are gone, with no redirect.
- [x] #3 R2's CORS rule allows console.lumeserve.com alone.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `environments/production/lume-api/values.yaml`: `lume.web.sign-in-url` becomes `https://console.lumeserve.com/sign-in` and `lume.web.allowed-origin` `https://console.lumeserve.com`.
- `terraform/cloudflare.tf`: `local.console_domains` holds `console.lumeserve.com` alone, so `app.lumeserve.com`'s Pages domain and CNAME are destroyed, and the files bucket's CORS rule allows `https://console.lumeserve.com` alone. No redirect. The two `moved` blocks LUME-119 added go: production's state still holds the old addresses, since `main` has not been fast-forwarded, and the net change is the same.
- `docs/README.md`: the zone's SSL row and Console name `console` alone.

This task closes slice 0. After `main` is fast-forwarded and applied, check in production: sign in from an email link at console.lumeserve.com, and change the logo.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Since the slice lands as one fast-forward, LUME-119's `moved` blocks never reach production's state: this pull request's plan, against that state, destroys `cloudflare_pages_domain.console` and `cloudflare_dns_record.app` and creates `console.lumeserve.com`'s pair (2 to add, 2 to change, 2 to destroy; the second change is LUME-114's lifecycle drift).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/38
<!-- SECTION:FINAL_SUMMARY:END -->
