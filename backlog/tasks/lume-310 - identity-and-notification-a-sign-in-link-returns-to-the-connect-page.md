---
id: LUME-310
title: 'identity and notification: a sign-in link returns to the connect page'
status: To Do
assignee: []
created_date: '2026-12-18T23:01:10Z'
labels:
  - agents
  - console
milestone: m-4
dependencies:
  - LUME-293
type: feature
project: lume-api
ordinal: 255000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from identity `use-cases/request-sign-in-link.md` (`authorization`), `application.md`
(`SignInLinkRequested.authorization`), notification `application.md` (`SignInPage`),
`use-cases/send-sign-in-email.md`, `patterns/authentication.md`.

The class diagram it carries:

```mermaid
classDiagram
  class RequestSignInLinkRequest {
    +String email
    +String? authorization
  }
  class RequestSignInLink_Command {
    +Email email
    +AuthorizationId? authorization
  }
  class SignInLinkRequested {
    <<Event>>
    +UUID? authorization
  }
  class SendSignInEmail_Command {
    +UUID? authorization
  }
  class SignInPage {
    +link(token, authorization) String
  }
  RequestSignInLink_Command ..> SignInLinkRequested : carries it
  SignInLinkRequested ..> SendSignInEmail_Command
  SendSignInEmail_Command ..> SignInPage
```

The sequences are `request-sign-in-link.md`'s and `send-sign-in-email.md`'s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `POST /identity/sign-in-links` takes an optional `authorization`; one that isn't a UUID is 400 `request.field.malformed` on `authorization`
- [ ] #2 The email's link is `/sign-in?authorization=<id>#token=...` when one was sent, and `/sign-in#token=...` otherwise; an invite's never carries one
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
