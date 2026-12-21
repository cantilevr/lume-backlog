---
id: LUME-315
title: 'identity: refresh tokens'
status: In Progress
assignee: []
created_date: '2026-12-18T23:01:24Z'
updated_date: '2026-12-21T02:03:00Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-308
type: feature
project: lume-api
ordinal: 260000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Agents, The connection lives on, and ends cleanly.

Built from identity `use-cases/refresh-tokens.md`, `application.md` (`OAuthTokenStore.refresh`,
`OAuthTokenReader.connectionOf`, `OAuthToken.REUSE_GRACE`, `OAuthTokenReused`),
`modules/platform/limits/limits.md` (`AGENT_REFRESHES`). It ends connections with LUME-303's
`ConnectionStore.end`. Its tests follow RFC 6749 and 9700: a refresh token used twice, an access
token's secret sent as a refresh token, another known client's token.

The class diagram it carries:

```mermaid
classDiagram
  class RefreshTokens {
    <<CommandUseCase>>
    +permission OAUTH_TOKENS_ISSUE
    +execute(Command) IssuedTokens
  }
  class RefreshTokens_Command {
    +OAuthTokenValue refresh
    +String clientId
    +String? resource
  }
  class OAuthTokenStore {
    +refresh(token, clientId) IssuedTokens @OutsideAccount
  }
  class OAuthTokenReader {
    +connectionOf(value, clientId) Connection? @OutsideAccount
  }
  class LimitRule {
    <<enum>>
    AGENT_REFRESHES
  }
  RefreshTokens --> OAuthClientReader
  RefreshTokens --> OAuthTokenReader
  RefreshTokens --> PersonReader
  RefreshTokens --> OAuthTokenStore
  RefreshTokens --> ConnectionStore : end
  RefreshTokens --> RateLimits : AGENT_REFRESHES, by connection
```

The sequence is `refresh-tokens.md`'s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `grant_type=refresh_token` now works: a refresh token answers a new pair and can't be used again; the new refresh token lasts 30 days from now
- [ ] #2 A rotated token sent within 10 seconds is refused and the connection stays; after 10 seconds it ends the connection as `REFRESH_REUSED`
- [ ] #3 A person who no longer holds `identity:agents:connect` in the account has the connection ended as `MEMBERSHIP_GONE` at their next refresh
- [ ] #4 Over 60 refreshes in an hour on one connection is 429 `temporarily_unavailable`, counted in `lume.limit.refused`, while another connection's from the same address passes
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From identity's `use-cases/refresh-tokens.md`, `application.md`, `domain.md` and `platform/limits/limits.md`:

- **Domain**: `OAuthToken.REUSE_GRACE` (10 s) and `isInReuseGrace(now)`; `OAuthTokenReused(account, connection)`, beside `OAuthCodeReused`; `IdentityErrors.OAUTH_TOKEN_INVALID` (`identity.oauth_token.invalid`).
- **Limits**: `LimitRule.AGENT_REFRESHES` (1 hour) and `LimitSettings.agentRefreshesPerHour` (60, at least 1, `lume.limits.agent-refreshes-per-hour`).
- **Application**:
  - `OAuthTokenReader.connectionOf(value, client)`: the connection of one of the client's refresh tokens, live or not, read across accounts; none for no such token or another client's.
  - `OAuthTokenStore.refresh(value, client)`: `findByHash` with the refresh kind, `lock`, its connection read again after the lock; refuses an expired token, another client's, or an ended connection; refuses a token rotated within the grace; throws `OAuthTokenReused` for one rotated earlier; otherwise `rotate`, `update`, and inserts `OAuthToken.pair`.
  - `RefreshTokens` (`OAUTH_TOKENS_ISSUE`, not claimed): the resource check, `OAuthClientReader.byClientId`, `connectionOf`, `RateLimits.take(AGENT_REFRESHES, connection)` counting refusals in `lume.limit.refused` (as `RegisterClient` does), the ended check, `PersonReader.roleIn`, which ends the connection as `MEMBERSHIP_GONE` when it no longer grants `identity:agents:connect`, then `refresh`, catching `OAuthTokenReused` to end the connection as `REFRESH_REUSED`.
- **Web**: `OAuthController.token` branches on `grant_type`: `refresh_token` needs `refresh_token` and `client_id`, parses `OAuthTokenValue` and refuses anything not of a refresh token's form as `identity.oauth_token.invalid`; `OAuthErrors` maps that to `invalid_grant`.
- **Docs**: Exchange code's refusal row for `refresh_token` (now supported), and `application.md`'s diagram gains `OAuthTokenStore --> ConnectionRepository`, which its prose already needs.
- **Tests**: `OAuthTokenTest` for the grace; `RefreshTokensTest` for each refusal, rotation, reuse inside and after the grace, membership gone, the limit and its counter; `RefreshTokensWebTest` for the RFC 6749/9700 cases (a token used twice, an access token's secret as a refresh token, another known client's token, the 429 with another connection from the same address passing); `RateLimitsTest` and `LimitSettings` for the new rule.
<!-- SECTION:PLAN:END -->
