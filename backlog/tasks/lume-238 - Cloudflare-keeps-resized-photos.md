---
id: LUME-238
title: Cloudflare keeps resized photos
status: To Do
assignee: []
created_date: '2026-12-15T00:44:48Z'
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
- [ ] #1 Resized photos, `/_next/image` on `cellar.lumeserve.com`, are cached at Cloudflare for 30 days
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
