---
id: LUME-45
title: 'notification: send the sign-in email'
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-44
type: feature
project: lume-api
ordinal: 45000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: lume-api docs/modules/notification/README.md, use-cases/send-sign-in-email.md, adapters.md; modules/platform/observability/logging.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 On SignInLinkRequested, the email goes out through Resend in the person's language, from `lume.email.from`, with the link `lume.web.sign-in-url#token=...`
- [ ] #2 An invite's email names the account, from AccountApi.get
- [ ] #3 A link cancelled before sending sends nothing; a Resend failure throws, so the delivery is retried
- [ ] #4 The call to Resend writes its outside-call line and lume.outside.call
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
