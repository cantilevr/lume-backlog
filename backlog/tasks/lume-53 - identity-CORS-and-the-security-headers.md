---
id: LUME-53
title: 'identity: CORS and the security headers'
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-52
type: feature
project: lume-api
ordinal: 53000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-api docs/modules/identity/security.md, configuration.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A request from `lume.web.allowed-origin` passes CORS with credentials, for GET, POST, PUT, PATCH and DELETE, sending Content-Type and Idempotency-Key, and reads Lume-Trace-Id and Retry-After from the answer; a request from any other origin doesn't
- [ ] #2 Every response carries the security headers in modules/identity/security.md's table
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
