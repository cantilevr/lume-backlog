---
id: LUME-51
title: 'identity: ask for a sign-in link'
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-50
type: feature
project: lume-api
ordinal: 51000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-api docs/modules/identity/use-cases/request-sign-in-link.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 POST /identity/sign-in-links answers 202 for a known email and sends the email; an unknown email answers identity.email.unknown
- [ ] #2 A second request within the minute answers identity.link.too_soon with Retry-After
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
