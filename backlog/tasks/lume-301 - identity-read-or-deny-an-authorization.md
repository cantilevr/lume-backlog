---
id: LUME-301
title: 'identity: read or deny an authorization'
status: Done
assignee: []
created_date: '2026-12-18T23:00:44Z'
updated_date: '2026-12-20T04:28:00Z'
labels:
  - agents
  - console
milestone: m-4
dependencies:
  - LUME-300
type: feature
project: lume-api
ordinal: 246000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from identity `use-cases/get-authorization.md`, `use-cases/deny-authorization.md`, `web.md`
(`AgentController`, `AuthorizationResponse`, `RedirectResponse`), `application.md`
(`AuthorizationReader`, `AuthorizationView` with `clientKind`, `AuthorizationStore.deny`).

The class diagram it carries:

```mermaid
classDiagram
  class AgentController {
    +GET /identity/authorizations/[id]
    +POST /identity/authorizations/[id]/denial
  }
  class AuthorizationResponse {
    +String id
    +String clientName
    +String clientId
    +String clientKind
    +String redirectHost
    +Instant expiresAt
  }
  class RedirectResponse {
    +String redirectTo
  }
  class GetAuthorization {
    <<QueryUseCase>>
    +permission AUTHORIZATIONS_VIEW
  }
  class DenyAuthorization {
    <<CommandUseCase>>
    +permission AUTHORIZATIONS_DENY
  }
  class AuthorizationReader {
    <<ReadOnly>>
    +get(id) AuthorizationView @OutsideAccount
  }
  class AuthorizationStore {
    +deny(authorization) Authorization @OutsideAccount
  }
  AgentController ..> AuthorizationResponse
  AgentController ..> RedirectResponse
  GetAuthorization --> AuthorizationReader
  DenyAuthorization --> AuthorizationStore
```

The sequences are `get-authorization.md`'s and `deny-authorization.md`'s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A signed-in person reads a pending authorization: the client's name, id and kind, the host of its redirect URI, and when it expires
- [x] #2 Denying it marks it denied and answers `redirectTo`: the redirect URI with `error=access_denied`, its `state` and `iss`
- [x] #3 An unknown authorization is 404 `identity.authorization.not_found`; an expired or answered one is 422 `identity.authorization.expired` or `answered`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Domain: `Authorization.deny(now)` records `deniedAt`, and a shared `checkPending(now)` refuses with `Refused` `identity.authorization.expired` once its 10 minutes are up and `identity.authorization.answered` once approved or denied. Adds `AUTHORIZATION_NOT_FOUND`, `AUTHORIZATION_EXPIRED` and `AUTHORIZATION_ANSWERED` to `IdentityErrors`.
- Application: `AuthorizationReader.get(id)`, read-only and outside any account, finds the authorization, throws `NotFound` when there is none, checks it's pending with its clock (as `SessionReader.active` decides with `isActive`), and answers `AuthorizationView`. `clientKind` comes from the authorization's `ClientIdentifier` (`isDocument`), not from `oauth_client`, which has no row yet for a client whose document was only just fetched.
- `AuthorizationStore.deny(id)` locks the authorization, throws `NotFound` when there is none, lets the domain deny it, and updates it.
- `GetAuthorization` (`AUTHORIZATIONS_VIEW`) and `DenyAuthorization` (`AUTHORIZATIONS_DENY`), both held by `person`. Deny answers the redirect URI with `error=access_denied`, `state` when there is one, and `iss` from `OAuthIssuer`, through `RedirectUri.withQuery`.
- Web: `AgentController` with `GET /identity/authorizations/{id}` (`AuthorizationResponse`) and `POST /identity/authorizations/{id}/denial` (`RedirectResponse`), with `@Sends` and `@Refuses`; an id that isn't a UUID is 404 `identity.authorization.not_found`.
- Tests: domain (`AuthorizationTest`), the two use cases, the web tests for both endpoints (200, 401 without a session, 404, 422 expired and answered, a non-UUID id), and the permissions.
- Docs: `application.md` (reader, store, view), `domain.md` if needed, `web.md`, and the two use-case files: the reader decides pending, and it no longer reads the client.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: `clientKind` comes from the `clientId`, and `AuthorizationReader` no longer depends on `OAuthClientRepository`; the reader, not the use case, checks the authorization is pending. `application.md` and `get-authorization.md` now say so.
- `checkPending` refuses an approved or denied authorization as `answered` before it checks expiry, so an answered one stays `answered` after its 10 minutes.
- Deny's controller parses the id as Get's does: an id that isn't a UUID is 404 `identity.authorization.not_found` for both, and `deny-authorization.md`'s Refusals table says so.
- After review: `RedirectUri.withError(error, state, issuer)` is the one place that builds OAuth's error answer to an agent. `/oauth/authorize`'s errors and the denial both use it. `isPending` and `checkPending` are both built from private `isAnswered` and `isExpired`. The web tests are thinner (testing.md): expired and answered are the use case tests' job, and one 422 mapping stays.
- Deferred, as a draft for you: a shared parser for an id that must be a canonical UUID. `AgentController`, `ClientIdentifier` and `CallFilter` each have their own today. Disconnect (LUME-321) will need it too.
- `AgentBuilder.aPendingAuthorization` takes an optional `state`, for Deny's tests.
- Tests that move `TestClock` are in `@Isolated` nested classes (testing.md). Before I isolated them, they broke `RequestSignInLinkWebTest`'s within-the-minute check. In one later full run, the same test failed once more with a connection refused after 60s. It passed on its own and on the next full run, so it looks unrelated to this change.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/121
<!-- SECTION:FINAL_SUMMARY:END -->
