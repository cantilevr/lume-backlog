---
id: LUME-316
title: 'identity: revoke a token'
status: Done
assignee: []
created_date: '2026-12-18T23:01:27Z'
updated_date: '2026-12-21T11:23:00Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-315
type: feature
project: lume-api
ordinal: 261000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Agents, The connection lives on, and ends cleanly.

Built from identity `use-cases/revoke-token.md`, `web.md` (revocation, RFC 7009).

The class diagram it carries:

```mermaid
classDiagram
  class OAuthController {
    +POST /oauth/revoke
  }
  class RevokeToken {
    <<CommandUseCase>>
    +permission OAUTH_TOKENS_REVOKE
    +execute(Command)
  }
  class RevokeToken_Command {
    +OAuthTokenValue? token
    +String clientId
  }
  RevokeToken --> OAuthTokenReader : liveConnectionOf
  RevokeToken --> ConnectionStore : end, REVOKED
```

The sequence is `revoke-token.md`'s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Revoking a live access or refresh token ends its connection as `REVOKED`, so neither of its tokens works
- [x] #2 An expired, rotated, unknown or another client's token answers 200 too, and changes nothing
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From identity's `use-cases/revoke-token.md`, `application.md`, `web.md` and `testing.md`, which already describe it:

- **Permission**: `IdentityPermissions.OAUTH_TOKENS_REVOKE` (`identity:oauth-tokens:revoke`), among `anonymous`.
- **Application**:
  - `OAuthTokenReader.liveConnectionOf(value, client)`: `findByHash` with the value's own kind, live (`isLive`: not expired, not rotated), its connection read across accounts, the client's and not ended; none otherwise. Outside any account, read-only.
  - `RevokeToken` (`OAUTH_TOKENS_REVOKE`, not claimed): `Command(token: OAuthTokenValue?, clientId: String)`; `OAuthClientReader.byClientId` first (an unknown or malformed `client_id` does nothing), then `liveConnectionOf`; no token or no live connection does nothing; otherwise `ConnectionStore.end(account, connection, REVOKED)`, which deletes both tokens and is logged under the account.
- **Web**: `OAuthController.revoke`, `POST /oauth/revoke`, form-encoded: `token` and `client_id` required, non-empty and each sent once, and no parameter in the URL's query (`identity.oauth_request.invalid`, mapped to `invalid_request` naming it); `token_type_hint` and anything else ignored; `OAuthTokenValue.parse(token)` gives none for a value not of a token's form; answers 200 with no body.
- **Tests**: `RevokeTokenTest`, `RevokeTokenWebTest`, and `IdentityPermissionsTest` gains the permission.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- A connection names its client by `OAuthClientId`, but the request carries the `client_id` string. Agreed with the user that `RevokeToken` reads the client with `OAuthClientReader.byClientId`, as `RefreshTokens` does; `revoke-token.md`'s diagram and flow gain that step.
- Spring merges the URL's query with the form body, so revoke took a token from the query, putting its secret in URL logs. Agreed with the user to refuse a query parameter as `/oauth/token` does: `refuseQuery` is shared by both endpoints, and `revoke-token.md` and `web.md` say so. The refusal row also names an empty parameter, treated as one not sent.
- `openapi.json` and `mcp-tools.json` regenerated: their `Permission` enum and `x-held-outside-accounts` now list `identity:oauth-tokens:revoke`.
- `liveConnectionOf` keeps the `isEnded` check `application.md` prescribes, mirroring `active` and `refresh`, although ending a connection deletes its tokens, so no test can reach it on its own.
- Reviewed by a fresh-context reviewer over two rounds. Seven findings: the query parameters, the empty-parameter row, a renamed test, tests split to one condition each, `invalid_grant` asserted in the web test, and a test using its helper were all fixed. The seventh, the same `ClientIdentifier.parse`-then-`byClientId` code in `ExchangeCode`, `RefreshTokens` and `RevokeToken`, was first left for a later task, then done here as the user asked: `OAuthClientReader.byClientId(raw)` takes the raw `client_id` and answers none for one not of a client id's form, beside the `ClientIdentifier` form `ClientResolver` uses (`application.md` updated). `ExchangeCode` and `RefreshTokens` keep a one-line `clientOf` that refuses as `identity.oauth_client.unknown`, since inlining the throw puts `RefreshTokens.execute` over detekt's `ThrowsCount`. Nothing open.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/134
<!-- SECTION:FINAL_SUMMARY:END -->
