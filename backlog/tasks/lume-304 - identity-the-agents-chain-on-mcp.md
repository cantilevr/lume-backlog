---
id: LUME-304
title: 'identity: the agents'' chain on /mcp'
status: Done
assignee: []
created_date: '2026-12-18T23:00:53Z'
updated_date: '2026-12-20T12:30:00Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-303
  - LUME-296
type: feature
project: lume-api
ordinal: 249000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from identity `security.md` (`OAuthTokenFilter`, `BearerChallenge`, the agents' chain, its CORS,
`SessionFilter` on the everything-else chain, the sequence), `application.md` (`OAuthTokenReader.active`,
`OAuthTokenStore.touch`), `modules/platform/web/openapi.md` (`AgentCalls`). `/mcp` itself comes in LUME-306,
and a token's way through to a tool is checked with the first tool (LUME-308).

The class diagram it carries:

```mermaid
classDiagram
  class AgentCalls {
    <<object>>
    +paths /mcp, /oauth/**, /.well-known/**
  }
  class SecurityConfig {
    +agentChain(http, tokenReader, tokenStore, challenge, clock) SecurityFilterChain
  }
  class OAuthTokenFilter {
    +doFilter(request, response, chain)
  }
  class BearerChallenge {
    <<configuration>>
    +header() String
  }
  class SessionFilter {
    +doFilter(request, response, chain)
  }
  class OAuthTokenReader {
    <<ReadOnly>>
    +active(value) ActiveOAuthToken? @OutsideAccount
  }
  class OAuthTokenStore {
    <<Transactional>>
    +touch(token) Boolean @OutsideAccount
  }
  SecurityConfig ..> AgentCalls : the chain's paths, its CORS
  SecurityConfig ..> OAuthTokenFilter
  OAuthTokenFilter ..> OAuthTokenReader : the live access token
  OAuthTokenFilter ..> OAuthTokenStore : touch, at most hourly
  OAuthTokenFilter ..> BearerChallenge : when refused
  OAuthTokenFilter ..> AgentActor : the actor
  SessionFilter ..> OAuthTokenValue : refuses an agent's token
```

The sequence is `security.md`'s, The agents' chain.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A request to `/mcp` with no token, a session's token or a refresh token answers 401 `auth.required` with `WWW-Authenticate: Bearer` naming the protected resource's metadata; an access token that doesn't work adds `error="invalid_token"`
- [x] #2 A session cookie never reaches `/mcp`; an agent's access token on any path outside the agents' chain is refused 401 `auth.required`, and `/oauth/...` and `/.well-known/...` let any request through as the `AnonymousActor`
- [x] #3 Any origin may call `/mcp`, `/oauth/token`, `/oauth/register`, `/oauth/revoke` and `/.well-known/...` without credentials, with the design's methods and headers; no origin may call them with credentials
- [x] #4 A live access token lets the request through as its `AgentActor`, and its last use is recorded at most once an hour
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from identity's `security.md` (the agents' chain, its CORS, `OAuthTokenFilter`, `BearerChallenge`, `SessionFilter`), `application.md` (`OAuthTokenReader.active`, `OAuthTokenStore.touch`), `domain.md` (`OAuthToken.touch`), `testing.md`, and `platform/web/openapi.md` (`AgentCalls`).

- **Platform.** `AgentCalls` in `platform/security/`, beside `AdminCalls`: the chain's paths (`/mcp`, `/oauth/**`, `/.well-known/**`) and the paths its CORS opens (`/mcp`, `/oauth/token`, `/oauth/register`, `/oauth/revoke`, `/.well-known/**`).
- **Domain.** `OAuthToken.isTouchDue(now)` and `touch(now)`: due on first use, then once an hour from `lastUsedAt` (agreed below).
- **Application.** `OAuthTokenReader.active(value)`, read-only and outside any account: the access token by its hash (`findByHash` with the access kind), live, and its connection across accounts, not ended; or none. `ActiveOAuthToken(token, connection)`. `OAuthTokenStore.touch(token)`: locks the token, decides again under it, updates it, as `SessionStore.touch` does. `OAuthIssuer.resourceMetadata`, from `RESOURCE_METADATA_PATH`.
- **Security.** `BearerChallenge`, from `OAuthIssuer.resourceMetadata`: `WWW-Authenticate: Bearer resource_metadata="<issuer>/.well-known/oauth-protected-resource/mcp"`, with `error="invalid_token"` for a token that doesn't work. `OAuthTokenFilter`: only on `/mcp`, reads `Authorization: Bearer` (scheme in any case); refuses no token, a session's or a refresh token with the challenge, and a token `active` doesn't answer with the challenge and `invalid_token`, both with the problem `auth.required`; touches when due; sets `AgentActor`. `/oauth/...` and `/.well-known/...` pass as `AnonymousActor`. `SecurityConfig.agentChain`, ordered between the admin chain and everything else: stateless, the same security headers, no `SessionFilter` and no `StrayApiKeyFilter`, with its own CORS: any origin, no credentials, `GET, POST, DELETE, OPTIONS`, the MCP headers, exposing `WWW-Authenticate`, `Retry-After`, `Lume-Trace-Id`, 10 minutes.
- **Fixtures.** `AgentCallController` (test): `CallSeen` at `POST /mcp`, `/oauth/fixture/call` and `/.well-known/fixture/call`. LUME-306 replaces its `/mcp` with the real endpoint.
- **Tests.** `OAuthTokenTest` for the touch; `AgentChainTest` (web) for each criterion; `AgentCorsTest`; a `SecurityHeadersTest` case for the agents' chain.
- **Docs.** `security.md`, `domain.md`, `application.md`, `web.md`, `testing.md` and `platform/web/openapi.md` updated to match.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Agreed with the user before building:

- The tests see the actor on `/mcp` through a test controller, `AgentCallController`, until LUME-306 brings the real `/mcp`, **which must replace it**. LUME-306's description now says so (lume-backlog 05578c9).
- The agents' chain ignores `Lume-Api-Key`: no `StrayApiKeyFilter` there. `security.md`'s "anywhere else" now says the everything-else chain.
- An access token's touch is due on its first use, then hourly from `lastUsedAt`. Counted from `createdAt`, an access token (which lives an hour) would never be touched. In practice each access token is recorded once, since it expires before a second touch is due; `domain.md` says so.

Found and decided while building, and in review:

- `SessionFilter` already refuses an agent's token on the everything-else chain without looking it up: `lume_at_...` isn't a session `Token`'s form, so `Token.parse` rejects it. No extra branch was added; `AgentChainTest` checks it. `SessionFilter.bearerOf` is shared with `OAuthTokenFilter`.
- `OAuthTokenFilter` matches `/mcp` with the same `PathPatternRequestMatcher` as the chain.
- `AgentCalls` holds three constants rather than an array, since spreading one into `securityMatcher` fails detekt's `SpreadOperator`.
- Review, decided by the user: `OAuthTokenReader.active` reads no client (nothing used it, and the foreign key keeps it while its connection exists), so `ActiveOAuthToken` has no `client`. The metadata URL lives on `OAuthIssuer` (`resourceMetadata`, `RESOURCE_METADATA_PATH`), read by both `OAuthMetadataController` and `BearerChallenge`. `BearerChallenge` is a component with `header(invalidToken)`, since the header has two forms.
- Review: given/when/then markers in `AgentCorsTest`; the agents' chain's security headers tested; `OAuthTokenStore.touch` keeps its `Boolean`, as documented and as `SessionStore.touch` does. All points settled with the reviewer.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/124
<!-- SECTION:FINAL_SUMMARY:END -->
