---
id: LUME-310
title: 'identity and notification: a sign-in link returns to the connect page'
status: Done
assignee: []
created_date: '2026-12-18T23:01:10Z'
updated_date: '2026-12-21T01:20:00Z'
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
- [x] #1 `POST /identity/sign-in-links` takes an optional `authorization`; one that isn't a UUID is 400 `request.field.malformed` on `authorization`
- [x] #2 The email's link is `/sign-in?authorization=<id>#token=...` when one was sent, and `/sign-in#token=...` otherwise; an invite's never carries one
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From identity `use-cases/request-sign-in-link.md`, `application.md` (`SignInLinkRequested.authorization`), `web.md`; notification `application.md` (`SignInPage`, `EmailComposer`), `use-cases/send-sign-in-email.md`; `patterns/authentication.md`.

- **`RequestSignInLinkRequest.authorization: UUID?`** (optional). Jackson refuses one that isn't a UUID as 400 `request.field.malformed` on `authorization`, as `OfferRequest.id` does; the spec shows `format: uuid`.
- **`RequestSignInLink.Command.authorization: AuthorizationId?`**, which the controller builds from the request; `PersonStore.requestSignInLink(email, authorization)` passes it to `SignInLinkRequested`. The API doesn't look it up.
- **`SignInLinkRequested.authorization: UUID?`**: the front door's event carries the raw UUID, since `AuthorizationId` is `identity`'s internal. An invite publishes none.
- **`SendSignInEmail.Command.authorization: UUID?`**, from `SignInLinkListener`; `EmailComposer.compose` takes it and builds the link: `lume.web.sign-in-url`, `?authorization=<id>` when there is one, then `#token=...` (`SignInPage`).
- **Tests**: `RequestSignInLinkWebTest` (a UUID is accepted; one that isn't is 400 `request.field.malformed` on `authorization`); `RequestSignInLinkTest` (the event carries the authorization, and none when none was sent); `SendSignInEmailTest` (the link carries `?authorization=` when the command has one, not otherwise; an invite's doesn't); `InviteOwner`'s event carries none.
- **Docs**: identity `web.md` (`RequestSignInLinkRequest`), and any layer or use-case file that doesn't already say so.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **`authorization` is a `UUID?` in the request**, not the task diagram's `String?` (agreed with the user): as cellar's `OfferRequest.id`, Jackson refuses a non-UUID as malformed on the field, and the spec shows `format: uuid`.
- **`EmailComposer.compose` takes the recipient's `PersonSummary`** instead of its language and email separately: with the authorization it would have had six parameters, past detekt's `LongParameterList`. `notification/application.md` says so.
- **`identity/web.md`** gains `RequestSignInLinkRequest.authorization` and how the controller passes it on; `identity/application.md`'s `PersonStore.requestSignInLink` takes it. The use-case files' sequences name the authorization and the recipient; the event's docs already said the rest.
- **Review:** settled with a fresh-context reviewer in two rounds; the fixes (two sequences, one named argument) are in their own commit.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/131
<!-- SECTION:FINAL_SUMMARY:END -->
