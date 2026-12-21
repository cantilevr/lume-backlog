---
id: LUME-314
title: An agent connects, end to end
status: In Review
assignee: []
created_date: '2026-12-18T23:01:22Z'
updated_date: '2026-12-21T01:41:00Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-309
  - LUME-313
type: feature
project: lume-api
ordinal: 259000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from identity `testing.md` (a test connects with the MCP Java SDK's own client, through every step
from the 401 to a tool call), `modules/platform/mcp/mcp.md` (Testing). Console's part is played by the
test.

This task closes the slice. Once the slice lands with the "land milestone" workflow, `deliver` off
(doc-6), check, in production: Claude Code, given
`https://api.lumeserve.com/mcp`, opens the connect page, you sign in from the email's link, allow it,
and it reads the account. Refresh tokens come in slice 2, so after an hour it has to connect again.

Docs to update: doc-46, Connecting: as built; doc-5, the API: the MCP server and lume's OAuth server.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The MCP Java SDK's client, given only `<issuer>/mcp`, finds the metadata, registers, is allowed, exchanges the code and calls `account_get_account`
- [ ] #2 The same with a client named by a metadata document, served to the API through the test's fake fetcher
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From identity `testing.md` (a test connects with the MCP Java SDK's own client, through every step from the 401 to a tool call) and `security.md`, `web.md` (the metadata, `/oauth/authorize`, `/oauth/register`, `/oauth/token`, allowing an authorization); platform `mcp/mcp.md` (Testing); `patterns/testing.md`.

Agreed with the user before building, since the docs assume what the SDK doesn't offer:

- **The SDK has no OAuth client.** MCP Java SDK 2.2.1's client transports only offer a hook on a 401 (`authorizationErrorHandler`) and a request customizer. So a test fixture, `OAuthAgent`, plays the agent's OAuth part inside that hook, from the RFCs, with the JDK's `HttpClient`: it reads `resource_metadata` from `WWW-Authenticate`, fetches the protected resource's metadata, then the authorization server's. Then it registers, or names its metadata document's URL as its `client_id` when the server supports one. It makes a PKCE pair and sends `/oauth/authorize`. The test then plays Console: a person signs in and allows the authorization. Last, `OAuthAgent` exchanges the code at the token endpoint. The SDK's client sends every MCP request and retries with the bearer the customizer sets.
- **Its own context, on loopback.** The SDK client is given only `<issuer>/mcp`, so the issuer is the test server's real address: the test picks a free loopback port and starts its context there, with `lume.oauth.issuer=http://127.0.0.1:<port>` (which `OAuthIssuer` allows for tests).
- **Both revisions.** The 2026-07-28 client (`modern.client.McpClient` over `HttpClientMcpTransport`), and the earlier revisions' (`client.McpClient` over `HttpClientStreamableHttpTransport`, opening with `initialize`).

Build:

- `identity.testing.OAuthAgent`: the agent's OAuth steps, test-only, with a loopback redirect URI it never listens on: the test reads the code from the allow's `redirectTo`, and checks `state` and `iss` there.
- `AgentConnectsTest`, beside `McpEndpointTest` in `identity`'s `adapter/security`: an account (`account`'s `AccountBuilder`), its owner, then, on each revision, the SDK's client given `<issuer>/mcp` and the account's id lists the tools and calls `account_get_account`, which answers the account. Once with a registered client (#1), once with a metadata-document client served by `FakeClientMetadataFetcher` (#2).
- Docs: identity `testing.md` (the test, `OAuthAgent`, the context), platform `mcp/mcp.md` Testing.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Where it lives**: `AgentConnectsTest` sits in `identity`, beside `McpEndpointTest`, as identity's `testing.md` placed it. It imports `account`'s `AccountFixtures`, so that `account_get_account` has a real account to answer.
- **The SDK's hooks**: on 2026-07-28, `HttpClientMcpTransport` with `McpHttpAuthorizationErrorHandler.fromSync` and `McpHttpRequestCustomizer.fromSync`. On the earlier revisions, `HttpClientStreamableHttpTransport` with `McpHttpClientTransportAuthorizationErrorHandler` and `addHttpRequestCustomizer`, since the older forms are deprecated and the build fails on warnings. The two `McpClient`s clash, so they're imported as `ModernMcpClient` and `EarlierMcpClient`.
- **`OAuthAgent` checks what a real agent checks**: the protected resource's `resource` is the `/mcp` address it was given (RFC 9728), the issuer, S256, and the answer's `state` and `iss` (RFC 9207). Given a document, it asserts the server supports one and never registers. It connects once, so a token that works only for one request fails the test instead of passing by connecting again.
- **Console's part**: from the connect page's address, the test reads the authorization, signs the owner in, reads it (`GET /identity/authorizations/{id}`), and allows it (`POST /accounts/{id}/identity/agents`). It hands the `redirectTo` back to the agent. The redirect URI is loopback and never listened on.
- **Loopback**: the probe, `server.address` and the issuer share one address, `127.0.0.1`.
- **Review**: settled with a fresh-context reviewer in two rounds. All eight findings were fixed in their own commit.
<!-- SECTION:NOTES:END -->
