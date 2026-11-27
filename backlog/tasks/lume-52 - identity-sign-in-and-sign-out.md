---
id: LUME-52
title: 'identity: sign in and sign out'
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-51
type: feature
project: lume-api
ordinal: 52000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-api docs/configuration.md; modules/identity/use-cases/sign-in.md, sign-out.md, web.md, security.md; patterns/authentication.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 POST /identity/sessions with a live link's token marks it used and sets the `lume_session` cookie on `lume.web.cookie-domain`, host-only when unset, for 30 days
- [ ] #2 A sign-in link works for 15 minutes and an invite for 7 days; a used, cancelled or expired link answers identity.link.invalid
- [ ] #3 DELETE /identity/sessions/current ends the session and clears the cookie
- [ ] #4 A session in use is touched at most once an hour, refreshing its cookie, and one unused for 30 days has ended
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
