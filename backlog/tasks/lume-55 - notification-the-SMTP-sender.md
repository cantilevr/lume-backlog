---
id: LUME-55
title: 'notification: the SMTP sender'
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-54
type: feature
project: lume-api
ordinal: 55000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account. The end-to-end tests read the email from Mailpit, which only speaks SMTP.

Built from: lume-api docs/modules/notification/adapters.md, docs/configuration.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 With `lume.email.sender` set to `smtp`, the same email goes to `spring.mail.host` and `spring.mail.port`; with `resend`, through Resend
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
