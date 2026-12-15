---
id: LUME-239
title: End-to-end tests against the API
status: To Do
assignee: []
created_date: '2026-12-15T00:44:51Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-230
  - LUME-237
  - LUME-238
type: feature
project: lume-cellar
ordinal: 197000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Shared catalogue, A seller's catalogue opens.

Built from lume-cellar `patterns/testing.md`. Playwright runs on arm64 runners against the arm64 API image and its database; the seller is seeded through lume-cli's admin client and Console's calls to the API.

This task closes the slice. Check, in production: a claimed address shows its published wines, with "Privacy" opening the policy; a photo's second load is a Cloudflare cache HIT.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An end-to-end test: a seller with Cellar on, an address, a published wine and a draft has a catalogue showing the published wine and not the draft
- [ ] #2 CI's `e2e` runs it against the API on every pull request
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
