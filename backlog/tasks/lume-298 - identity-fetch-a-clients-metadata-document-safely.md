---
id: LUME-298
title: 'identity: fetch a client''s metadata document safely'
status: In Progress
assignee: []
created_date: '2026-12-18T23:00:36Z'
updated_date: '2026-12-20T01:58:00Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-292
type: feature
project: lume-api
ordinal: 243000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from identity `application.md` (`ClientMetadataFetcher`, `ClientMetadata`, the refused
addresses), `testing.md` (`HttpClientMetadataFetcherTest`, `FakeClientMetadataFetcher`),
`patterns/authentication.md`. The adapter's own tests run against WireMock over https; the fake is
built here for every other test.

The class diagram it carries:

```mermaid
classDiagram
  class ClientMetadataFetcher {
    <<interface>>
    +fetch(url) ClientMetadata
  }
  class HttpClientMetadataFetcher
  class FakeClientMetadataFetcher
  class ClientMetadata {
    +String clientId
    +String? clientName
    +List~String~ redirectUris
    +String? tokenEndpointAuthMethod
  }
  HttpClientMetadataFetcher ..|> ClientMetadataFetcher
  FakeClientMetadataFetcher ..|> ClientMetadataFetcher
  ClientMetadataFetcher ..> ClientMetadata
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A document is fetched over https only, and read as JSON into its client id, name, redirect URIs and auth method
- [ ] #2 A host resolving to a private, loopback, link-local or other refused range, in IPv4, IPv6 or IPv4-mapped form, or to one good and one refused address, isn't fetched; the address checked is the one connected to
- [ ] #3 An answer slower than 5 seconds, over 5 KB or redirecting is refused
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From identity `application.md` (`ClientMetadataFetcher`, `ClientMetadata`, "Fetching a client's metadata document", error codes), `testing.md` (`HttpClientMetadataFetcherTest`, `FakeClientMetadataFetcher`), `patterns/authentication.md` and `patterns/testing.md`:

- Port: `ClientMetadataFetcher.fetch(url: ClientIdentifier): ClientMetadata`, and `ClientMetadata` (`clientId`, `clientName?`, `redirectUris`, `tokenEndpointAuthMethod?`), in `core/application/port/`. `IdentityErrors.OAUTH_CLIENT_UNREADABLE`.
- Adapter, in `adapter/agent/`: `HttpClientMetadataFetcher`, through Spring's `RestClient` on Apache HttpClient 5 (`HttpComponentsClientHttpRequestFactory`), declared as a direct dependency, its version from Spring Boot's BOM.
  - The URL must be `https`, on port 443 (or none), with no user info; otherwise refused without a call.
  - `CheckedDns`, Apache's `DnsResolver`: resolves the host once, maps IPv4-mapped and -compatible IPv6 to IPv4, and refuses when any address is in a refused range (`RefusedAddresses`, the list in `application.md`); it answers only the addresses it checked, which the connection then dials. TLS keeps the host's name for SNI and hostname verification.
  - No redirects followed, no system proxy, no retries, no cookies. 5 seconds in all: connect and response timeouts, and a scheduled `cancel()` of the request at 5 s. The body is read up to 5 KB + 1 byte; over 5 KB, or a content type other than `application/json`, or a non-2xx status, is refused.
  - Reads `client_id`, `client_name`, `redirect_uris`, `token_endpoint_auth_method`, ignoring the rest.
  - Every failure throws `Refused(identity.oauth_client.unreadable)`. Each fetch is recorded by `OutsideCalls` as `client-metadata`.
  - Constructor takes the resolver, the address check and the https port, so the adapter test can reach WireMock on loopback and its port (agreed with the user); production uses the system resolver, `RefusedAddresses` and 443.
- Test fake: `FakeClientMetadataFetcher` (`serve`, `fail`, `fetchesOf`), `@TestComponent @Primary`, imported by `IdentityFixtures`.
- Tests: `HttpClientMetadataFetcherTest` against WireMock over https (reads the document; ignores other fields; refuses http, another port, user info; a redirect; a 6 s answer; a body over 5 KB; non-JSON; the resolver is asked once and the checked address is the one connected to); `RefusedAddressesTest` with every refused range in plain, IPv4-mapped and IPv4-compatible forms, a host answering one good and one refused address, and public addresses passing.
- Docs: `application.md` (the client, the injected seams), `testing.md` (the agreed test seam).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: Apache HttpClient 5, because the fetcher has to dial the exact address it checked (no DNS rebinding) and Java's HttpClient has no DNS hook. It's only for this adapter; the Resend adapter keeps its engine.
- Agreed with the user: `fetch` takes a `ClientIdentifier`; the adapter test injects the address check and the https port to reach WireMock, instead of a resolver answering a public address.
<!-- SECTION:NOTES:END -->
