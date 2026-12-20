---
id: LUME-303
title: 'identity: exchange an authorization code'
status: Done
assignee: []
created_date: '2026-12-18T23:00:50Z'
updated_date: '2026-12-20T10:48:00Z'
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
- [x] #1 A code with its client, redirect URI and a verifier meeting its S256 challenge answers 200 with an access token, a refresh token, `Bearer` and 3600
- [x] #2 An unknown client is 401 `invalid_client`; another known client's, an expired code, a wrong verifier or redirect URI is 400 `invalid_grant`; a `resource` naming another server is `invalid_target`
- [x] #3 A code used twice ends its connection as `REFRESH_REUSED`, its tokens deleted, logged under its account
- [x] #4 A grant type other than `authorization_code` is `unsupported_grant_type`, `refresh_token` included until refresh tokens arrive (LUME-315); a parameter sent twice is `invalid_request`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from identity's `use-cases/exchange-code.md`, `web.md`, `application.md`, `domain.md` and `testing.md`.

- **Domain.** `Authorization.redeem(connection, clientId, redirectUri, verifier, now)`: a used code throws `OAuthCodeReused(account, connection)`, checked first; then the client, the exact redirect URI, the code's minute, the S256 challenge and an ended connection are each refused alike as `identity.oauth_code.invalid`; otherwise it marks the code used. `OAuthCodeReused` is a new domain exception.
- **Application.** `AuthorizationStore.redeem(code, clientId, redirectUri, verifier)`, outside any account: `lockByCodeHash`, then the connection with `findAcrossAccounts`, the domain's `redeem`, `OAuthToken.pair`, update the authorization, insert both tokens; answers `IssuedTokens` (access, refresh, `expiresIn`). A new `ConnectionStore.end(@InAccount account, connection, reason)`: locks the connection, ends it unless ended, deletes its tokens, answers whether it ended it.
- **Use case.** `ExchangeCode`, `identity:oauth-tokens:issue`, anonymous, not claimed: checks `resource`, then the client through `OAuthClientReader.byClientId`, then redeems; on `OAuthCodeReused` it ends the connection with `REFRESH_REUSED` in its account (so it's logged there) and refuses `identity.oauth_code.invalid`.
- **Web.** `POST /oauth/token` on `OAuthController`, reading the parameters as a multi-value map: any parameter sent twice, in the URL's query, or missing is `invalid_request`; `grant_type` other than `authorization_code` is `unsupported_grant_type`; `Token.parse(code)` and `CodeVerifier.of` there. Answers `TokenResponse` (`Bearer`, 3600). `OAuthErrorHandler` maps the `Refused` codes to OAuth's errors (`invalid_grant`, 401 `invalid_client`, `invalid_request` with the parameter, `invalid_target`, `unsupported_grant_type`), handing every other refusal to `ProblemHandler`.
- **Errors.** `OAUTH_RESOURCE_INVALID`, `OAUTH_CODE_INVALID`, and the agreed `OAUTH_GRANT_TYPE_UNSUPPORTED`.
- **Fixtures.** `AgentBuilder.aConnection(account, person, client)` connects the real way (`start`, `approve`, `redeem`) and answers a `TestAgent`; `connected(agent)` sets the bearer; `endConnection(agent, reason)` ends it through `ConnectionStore.end`.
- **Tests.** Domain tests for `redeem`; `ExchangeCodeTest`, one per refusal row and the reuse; `ConnectionStore.end`'s; an `ExchangeCodeWebTest` from RFC 6749 and 7636; the permissions test.
- **Docs.** The identity docs above updated to the agreed choices below.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Agreed with the user before building:

- The redirect URI is compared exactly, as RFC 6749 4.1.3 asks, not with `RedirectUri.matches`.
- No `consumes` on `/oauth/token`, as on registration: a body of another type carries no parameters, and is `invalid_request` for its missing `grant_type`.
- Any parameter sent twice is `invalid_request`, naming it (RFC 6749 3.2), not only those lume reads.
- An unsupported grant type logs a new code, `identity.oauth_request.grant_type_unsupported`.
- `redeem` takes the connection, read right after the lock, so the domain can throw `OAuthCodeReused` with its account, and refuses an ended connection itself.

Found and decided while building, and in review:

- A parameter sent empty counts as missing (RFC 6749 3.2).
- Among the checks on the code, reuse comes first (RFC 6749 4.1.2): a second exchange that passes the request's own checks (parameters, a known client, no other `resource`) ends the connection whoever sends it.
- An unclaimed command runs under a fresh id, so the use case test finds the reuse's log entry among the account's commands, not by the test's command id.
- `OAuthErrorHandler` now handles `Refused` (unmapped codes go to `ProblemHandler`, which it calls) and `InvalidValue` (as the `Refused` with its code, for `CodeVerifier.of`).
- Review: parameters in the URL's query are refused (the servlet merges them with the body's, and a code and verifier in a URL can reach outside logs); every required parameter is read before the code's form, as the Refusals table orders them; `ConnectionStore.end` answers false for a connection deleted meanwhile instead of failing; an impossible guard in `Authorization.redeem` dropped; diagram edges added. All points settled with the reviewer.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/123
<!-- SECTION:FINAL_SUMMARY:END -->
