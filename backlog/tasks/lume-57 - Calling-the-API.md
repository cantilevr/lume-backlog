---
id: LUME-57
title: Calling the API
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-56
type: feature
project: lume-console
ordinal: 57000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-console docs/patterns/data.md, errors.md, routing.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Calls go through @cantilevr/lume-api-client and one hook per use case in each feature's api/ folder; the dev server reaches the API through the /api proxy
- [ ] #2 A 401 sends you to /sign-in?ended once GET /identity/me has answered in this tab, and to /sign-in before that
- [ ] #3 Console opening, moving between pages and a running action show as patterns/data.md says, with its pendingMs and pendingMinMs; the opening state as designed (#opening)
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
