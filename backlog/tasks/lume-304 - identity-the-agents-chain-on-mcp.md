---
id: LUME-304
title: 'identity: the agents'' chain on /mcp'
status: In Progress
assignee: []
created_date: '2026-12-18T23:00:53Z'
updated_date: '2026-12-20T11:50:00Z'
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
- [ ] #1 A request to `/mcp` with no token, a session's token or a refresh token answers 401 `auth.required` with `WWW-Authenticate: Bearer` naming the protected resource's metadata; an access token that doesn't work adds `error="invalid_token"`
- [ ] #2 A session cookie never reaches `/mcp`; an agent's access token on any path outside the agents' chain is refused 401 `auth.required`, and `/oauth/...` and `/.well-known/...` let any request through as the `AnonymousActor`
- [ ] #3 Any origin may call `/mcp`, `/oauth/token`, `/oauth/register`, `/oauth/revoke` and `/.well-known/...` without credentials, with the design's methods and headers; no origin may call them with credentials
- [ ] #4 A live access token lets the request through as its `AgentActor`, and its last use is recorded at most once an hour
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from identity's `security.md` (the agents' chain, its CORS, `OAuthTokenFilter`, `BearerChallenge`, `SessionFilter`), `application.md` (`OAuthTokenReader.active`, `OAuthTokenStore.touch`), `domain.md` (`OAuthToken.touch`), `testing.md`, and `platform/web/openapi.md` (`AgentCalls`).

- **Platform.** `AgentCalls` in `platform/security/`, beside `AdminCalls`: the chain's paths (`/mcp`, `/oauth/**`, `/.well-known/**`) and the paths its CORS opens (`/mcp`, `/oauth/token`, `/oauth/register`, `/oauth/revoke`, `/.well-known/**`).
- **Domain.** `OAuthToken.isTouchDue(now)` and `touch(now)`: due on first use, then once an hour from `lastUsedAt` (agreed below).
- **Application.** `OAuthTokenReader.active(value)`, read-only and outside any account: the access token by its hash (`findByHash` with the access kind), live, its connection across accounts and not ended, and its client; or none. `ActiveOAuthToken(token, connection, client)`. `OAuthTokenStore.touch(token)`: locks the token, decides again under it, updates it, as `SessionStore.touch` does.
- **Security.** `BearerChallenge`, from `OAuthIssuer`: `WWW-Authenticate: Bearer resource_metadata="<issuer>/.well-known/oauth-protected-resource/mcp"`, adding `error="invalid_token"` for a token that doesn't work. `OAuthTokenFilter`: only on `/mcp`, reads `Authorization: Bearer` (scheme in any case), refuses no token, a session's or a refresh token with the challenge, a token `active` doesn't answer with the challenge and `invalid_token`, both with the problem `auth.required`; touches when due; sets `AgentActor`. `/oauth/...` and `/.well-known/...` pass as `AnonymousActor`. `SecurityConfig.agentChain`, ordered between the admin chain and everything else, stateless, same security headers, no `SessionFilter` and no `StrayApiKeyFilter`, with its own CORS: any origin, no credentials, `GET, POST, DELETE, OPTIONS`, the MCP headers, exposing `WWW-Authenticate`, `Retry-After`, `Lume-Trace-Id`, 10 minutes.
- **Fixtures.** `AgentCallController` (test): `CallSeen` at `GET`/`POST /mcp`, `/oauth/fixture/call` and `/.well-known/fixture/call`. LUME-306 replaces its `/mcp` with the real endpoint.
- **Tests.** `OAuthTokenTest` for the touch; an `AgentChainTest` (web) for each criterion; agents' CORS in a test beside `CorsTest`; `SessionFilterTest` for an agent's token on the everything-else chain.
- **Docs.** `security.md`, `domain.md`, `application.md`, `testing.md` to match.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Agreed with the user before building:

- The tests see the actor on `/mcp` through a test controller, `AgentCallController`, until LUME-306 brings the real `/mcp`, which must replace it.
- The agents' chain ignores `Lume-Api-Key`: no `StrayApiKeyFilter` there. `security.md`'s "anywhere else" becomes the everything-else chain.
- An access token's touch is due on its first use, then hourly from `lastUsedAt`: counted from `createdAt`, an access token, which lives an hour, would never be touched.
<!-- SECTION:NOTES:END -->
