---
id: LUME-303
title: 'identity: exchange an authorization code'
status: To Do
assignee: []
created_date: '2026-12-18T23:00:50Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-302
  - LUME-295
type: feature
project: lume-api
ordinal: 248000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from identity `use-cases/exchange-code.md`, `web.md` (`OAuthController.token`, `TokenResponse`,
the OAuth error table), `application.md` (`AuthorizationStore.redeem`, `IssuedTokens`,
`ConnectionStore.end`, `OAuthCodeReused`), `testing.md` (`aConnection`, `connected`, `endConnection`:
they connect the real way, through `approve` and `redeem`, and every later agent test uses them). Its tests follow RFC 6749 and 7636: a code
used twice, an unknown or another known client, an expired code, a verifier that doesn't meet the
challenge, a redirect URI that doesn't match, and a `resource` naming another server.

The class diagram it carries:

```mermaid
classDiagram
  class OAuthController {
    +POST /oauth/token
  }
  class TokenResponse {
    +String access_token
    +String refresh_token
    +String token_type
    +Long expires_in
  }
  class ExchangeCode {
    <<CommandUseCase>>
    +permission OAUTH_TOKENS_ISSUE
    +execute(Command) IssuedTokens
  }
  class ExchangeCode_Command {
    +Token code
    +String clientId
    +String redirectUri
    +CodeVerifier verifier
    +String? resource
  }
  class AuthorizationStore {
    +redeem(code, clientId, redirectUri, verifier) IssuedTokens @OutsideAccount
  }
  class ConnectionStore {
    <<Transactional>>
    +end(@InAccount account, connection, reason) Boolean
  }
  class IssuedTokens {
    +OAuthTokenValue access
    +OAuthTokenValue refresh
    +Duration expiresIn
  }
  class OAuthCodeReused {
    <<exception>>
  }
  OAuthController ..> TokenResponse
  ExchangeCode --> AuthorizationStore
  ExchangeCode --> ConnectionStore : on a reused code, REFRESH_REUSED
  ExchangeCode ..> IssuedTokens
  AuthorizationStore ..> OAuthCodeReused
```

The sequence is `exchange-code.md`'s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A code with its client, redirect URI and a verifier meeting its S256 challenge answers 200 with an access token, a refresh token, `Bearer` and 3600
- [ ] #2 An unknown client is 401 `invalid_client`; another known client's, an expired code, a wrong verifier or redirect URI is 400 `invalid_grant`; a `resource` naming another server is `invalid_target`
- [ ] #3 A code used twice ends its connection as `REFRESH_REUSED`, its tokens deleted, logged under its account
- [ ] #4 A grant type other than `authorization_code` is `unsupported_grant_type`, `refresh_token` included until refresh tokens arrive (LUME-315); a parameter sent twice is `invalid_request`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
