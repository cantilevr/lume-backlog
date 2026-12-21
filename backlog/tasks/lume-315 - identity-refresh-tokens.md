---
id: LUME-315
title: 'identity: refresh tokens'
status: Done
assignee: []
created_date: '2026-12-18T23:01:24Z'
updated_date: '2026-12-21T02:40:00Z'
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
- [x] #1 `grant_type=refresh_token` now works: a refresh token answers a new pair and can't be used again; the new refresh token lasts 30 days from now
- [x] #2 A rotated token sent within 10 seconds is refused and the connection stays; after 10 seconds it ends the connection as `REFRESH_REUSED`
- [x] #3 A person who no longer holds `identity:agents:connect` in the account has the connection ended as `MEMBERSHIP_GONE` at their next refresh
- [x] #4 Over 60 refreshes in an hour on one connection is 429 `temporarily_unavailable`, counted in `lume.limit.refused`, while another connection's from the same address passes
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `LUME-314`'s pull request was closed unmerged, so this branches from `cellar/agents` without it.
- `OAuthTokenStore.refresh` re-reads the connection after locking the token, as `application.md`'s prose says; its class diagram lacked the `OAuthTokenStore --> ConnectionRepository` arrow, now added.
- `refresh-tokens.md` brought in line with the code: `RefreshTokens --> OAuthIssuer`, the `resource` check as the flow's first step (as in Exchange code), and the `invalid_request` row naming empty and query parameters, which the shared `sentOnce` refuses.
- The use case doesn't check `isEnded` itself: ending a connection deletes its tokens, so `connectionOf` finds none, and a race is caught by the store after its lock.
- `connectionOf` and `refresh` take the client's `OAuthClientId`, which the connection names. `liveConnectionOf` is left to LUME-316 (revoking).
- `Role` has only `OWNER`, so `MEMBERSHIP_GONE` is tested by removing the membership.
- CI's `check` ran out of memory compiling the tests (`GC overhead limit exceeded`), as it had on LUME-308 and LUME-314: the repo had no `gradle.properties`. Agreed with the user to add one here, giving Gradle and the Kotlin compiler 2 GB each, noted in `patterns/testing.md`.
- `GetAccountToolTest`'s logging test then failed in CI as it had on LUME-308: `RequestBoundary` writes a request's line after the answer is sent, so a test calling over HTTP could read the output before it. `LogLines.afterRequest`/`requestLine` wait for that line (the request's last), used by `GetAccountToolTest`, `McpEndpointTest` and `RequestBoundaryTest`. Fixed here, as the user asked.
- Reviewed by a fresh-context reviewer: four findings (a redundant `isEnded` guard, two `refresh-tokens.md` mismatches, the 429 web test sharing its address with the class), all fixed in `LUME-315: refresh checks only what its flow names`; nothing open.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/133
<!-- SECTION:FINAL_SUMMARY:END -->
