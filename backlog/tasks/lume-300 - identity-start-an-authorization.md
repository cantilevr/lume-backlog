---
id: LUME-300
title: 'identity: start an authorization'
status: In Progress
assignee: []
created_date: '2026-12-18T23:00:41Z'
updated_date: '2026-12-20T03:31:00Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-296
  - LUME-297
  - LUME-299
  - LUME-293
type: feature
project: lume-api
ordinal: 245000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from identity `use-cases/start-authorization.md`, `web.md` (`OAuthController.authorize`,
`RedirectUri.withQuery`), `application.md` (`AuthorizationStore.start`), `testing.md`
(`aPendingAuthorization`). Its tests follow RFC 6749 and 7636: a `plain` challenge refused, an error
sent to a redirect URI that has a query keeps it, a loopback redirect matching on any port and an
`https` one only exactly.

The class diagram it carries:

```mermaid
classDiagram
  class OAuthController {
    +GET /oauth/authorize
  }
  class StartAuthorization {
    <<CommandUseCase>>
    +permission AUTHORIZATIONS_START
    +execute(Command) AuthorizationStart
  }
  class StartAuthorization_Command {
    +String? clientId
    +String? redirectUri
    +String? responseType
    +String? codeChallenge
    +String? codeChallengeMethod
    +String? state
    +String? resource
  }
  class AuthorizationStart {
    <<sealed>>
  }
  class Started {
    +AuthorizationId authorization
  }
  class ToConsole {
    +String code
  }
  class BackToClient {
    +RedirectUri redirectUri
    +String error
    +String? state
  }
  class AuthorizationStore {
    <<Transactional>>
    +start(resolved, redirectUri, challenge, state) Authorization @OutsideAccount
  }
  AuthorizationStart <|-- Started
  AuthorizationStart <|-- ToConsole
  AuthorizationStart <|-- BackToClient
  StartAuthorization --> ClientResolver
  StartAuthorization --> AuthorizationStore
```

The sequence is `start-authorization.md`'s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A good request is kept as a pending authorization and redirected to `<connect-url>?authorization=<id>`; nothing about the client is saved
- [ ] #2 An unknown or unreadable client, or a redirect URI it doesn't list, is redirected to `<connect-url>?error=<code>`, never to the redirect URI
- [ ] #3 Any other fault goes back to the redirect URI with OAuth's `error`, the `state` and `iss`, keeping the URI's own query: a response type other than `code`, a missing or non-S256 challenge, a `state` over 1,000 characters, a `resource` other than `<issuer>/mcp`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From identity `use-cases/start-authorization.md`, `web.md` (`OAuthController`, OAuth's errors), `domain.md` (`Authorization`, `RedirectUri`, `CodeChallenge`), `application.md` (`AuthorizationStore.start`, `ClientResolver`), `testing.md` (`aPendingAuthorization`) and `patterns/testing.md`:

- `IdentityPermissions.AUTHORIZATIONS_START` (`identity:authorizations:start`), among `anonymous`.
- `OAuthIssuer` moves from `adapter/web/` to `core/application/service/` (as `notification`'s `SignInPage`), so the use case reads `<issuer>/mcp`; the controllers keep using it.
- `AuthorizationStore` (`@Transactional`, `@OutsideAccount start(resolved, redirectUri, challenge, state)`): builds the `AuthorizationRequest` (the client's identifier and name; its `ClientDocument`, redirect URIs and `fetchedAt`, only when the resolver fetched it), `Authorization.start`, inserts it. Writes no client.
- `StartAuthorization` (`CommandUseCase`, not claimed), its `Command` of the raw parameters plus the names of the parameters sent more than once, answering the sealed `AuthorizationStart`:
  1. `ClientIdentifier.parse` + `ClientResolver.resolve`: a refusal is `ToConsole(unknown | unreadable)`.
  2. `RedirectUri.of` + `client.accepts`: else `ToConsole(redirect_invalid)`.
  3. In order, `BackToClient(redirectUri, error, state)`: `response_type` not `code` → `unsupported_response_type`; `CodeChallenge.of`, a `code_challenge_method` other than `S256` (a missing one included), a `state` over 1,000 → `invalid_request`; a `resource` sent and not `<issuer>/mcp` → `invalid_target`.
  4. `AuthorizationStore.start` → `Started(id)`.
  A parameter sent twice counts as that parameter invalid, with the same routing (a duplicated `state` isn't echoed back).
- `OAuthController.authorize`, `GET /oauth/authorize`: reads the query as a multi-value map, sends the command, answers 302: `<connect-url>?authorization=<id>`, `<connect-url>?error=<code>`, or `RedirectUri.withQuery(error, state, iss)`.
- `AgentBuilder.aPendingAuthorization(client, redirectUri, verifier)` → `PendingAuthorization(authorization, verifier)`, through `AuthorizationStore.start`.
- Tests: `StartAuthorizationTest` (use case: one test per variation and refusal row, the saved authorization read back, no client saved, a fetched document kept, a stale one served), `StartAuthorizationWebTest` (each redirect; RFC 6749/7636 cases: a `plain` method refused, an error to a redirect URI with a query keeps it, loopback on any port, https only exactly, a duplicated parameter), `IdentityPermissionsTest` updated.
- Docs: `start-authorization.md`, `application.md`, `web.md`, `testing.md` follow the code (OAuthIssuer's place, duplicates, missing method).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: `OAuthIssuer` moves to the application layer, so `StartAuthorization` reads the resource without importing an adapter.
- Agreed with the user: a missing `code_challenge_method` is refused as `invalid_request` (RFC 7636 reads it as `plain`).
- Agreed with the user: a parameter sent twice at `/oauth/authorize` counts as that parameter being invalid, routed as its own refusal (RFC 6749, 3.1).
<!-- SECTION:NOTES:END -->
