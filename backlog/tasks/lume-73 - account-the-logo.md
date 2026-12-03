---
id: LUME-73
title: 'account: the logo'
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-03T01:15:52Z'
labels: []
milestone: m-0
dependencies:
  - LUME-72
type: feature
project: lume-api
ordinal: 73000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 5: The logo.

Built from: lume-api docs/modules/account/use-cases/prepare-logo-upload.md, change-logo.md, remove-logo.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 POST /accounts/{accountId}/logo/upload returns an upload; PUT /accounts/{accountId}/logo accepts it; DELETE removes the logo
- [ ] #2 A file that isn't PNG, JPEG or WebP, or is over 2 MB, is refused on its field; a key from another account counts as not uploaded
- [ ] #3 GET /accounts/{accountId} returns the logo's URL on files.lumeserve.com
- [ ] #4 When R2 times out or answers 5xx, the request answers 503 server.unavailable, without Retry-After, through a new Unavailable refusal
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
