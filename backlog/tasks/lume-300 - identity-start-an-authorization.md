---
id: LUME-300
title: 'identity: start an authorization'
status: To Do
assignee: []
created_date: '2026-12-18T23:00:41Z'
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
