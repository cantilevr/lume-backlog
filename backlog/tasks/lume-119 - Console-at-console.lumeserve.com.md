---
id: LUME-119
title: Console at console.lumeserve.com
status: To Do
assignee: []
created_date: '2026-12-08T15:24:54Z'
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
