---
id: LUME-119
title: Console at console.lumeserve.com
status: In Progress
assignee: []
created_date: '2026-12-08T15:24:54Z'
updated_date: '2026-12-09T00:02:00Z'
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
- [ ] #1 console.lumeserve.com serves Console's build from Cloudflare Pages, beside app.lumeserve.com, once lume-infra's `main` is fast-forwarded after this task.
- [ ] #2 R2's CORS rule allows uploads from console.lumeserve.com too.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
In `terraform/cloudflare.tf`:

- A second Pages custom domain on `lume-console`, `console.lumeserve.com`, beside `app.lumeserve.com`, with its own proxied CNAME to the project's `pages.dev` address.
- The files bucket's CORS rule allows `https://console.lumeserve.com` as well as `https://app.lumeserve.com`.

`app.lumeserve.com` stays until LUME-121 removes it. Production's `lume-api` values are not touched here (LUME-121).

In `docs/README.md`: the zone's SSL row, Files (CORS) and Console (custom domains) name both addresses.

Verified by the pull request's terraform plan (two resources added, the CORS rule changed in place), and in production once `main` is fast-forwarded and applied: console.lumeserve.com serves Console, and an upload from it is allowed by R2.
<!-- SECTION:PLAN:END -->
