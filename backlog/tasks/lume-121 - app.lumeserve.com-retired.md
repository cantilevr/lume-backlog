---
id: LUME-121
title: app.lumeserve.com retired
status: To Do
assignee: []
created_date: '2026-12-08T15:24:58Z'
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
- [ ] #1 Sign-in links and the API's CORS name console.lumeserve.com, through lume-api's production `values.yaml`.
- [ ] #2 app.lumeserve.com answers nothing: its DNS record and its Pages domain are gone, with no redirect.
- [ ] #3 R2's CORS rule allows console.lumeserve.com alone.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
