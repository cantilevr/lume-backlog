---
id: LUME-301
title: 'identity: read or deny an authorization'
status: In Progress
assignee: []
created_date: '2026-12-18T23:00:44Z'
updated_date: '2026-12-20T04:02:00Z'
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
- [ ] #1 A signed-in person reads a pending authorization: the client's name, id and kind, the host of its redirect URI, and when it expires
- [ ] #2 Denying it marks it denied and answers `redirectTo`: the redirect URI with `error=access_denied`, its `state` and `iss`
- [ ] #3 An unknown authorization is 404 `identity.authorization.not_found`; an expired or answered one is 422 `identity.authorization.expired` or `answered`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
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
- Agreed with the user: `clientKind` comes from the `clientId`, and `AuthorizationReader` no longer depends on `OAuthClientRepository`; the reader, not the use case, checks the authorization is pending.
<!-- SECTION:NOTES:END -->
