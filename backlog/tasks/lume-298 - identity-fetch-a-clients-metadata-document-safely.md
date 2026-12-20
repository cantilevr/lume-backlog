---
id: LUME-298
title: 'identity: fetch a client''s metadata document safely'
status: Done
assignee: []
created_date: '2026-12-18T23:00:36Z'
updated_date: '2026-12-20T02:54:00Z'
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
- [x] #1 A document is fetched over https only, and read as JSON into its client id, name, redirect URIs and auth method
- [x] #2 A host resolving to a private, loopback, link-local or other refused range, in IPv4, IPv6 or IPv4-mapped form, or to one good and one refused address, isn't fetched; the address checked is the one connected to
- [x] #3 An answer slower than 5 seconds, over 5 KB or redirecting is refused
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From identity `application.md` (`ClientMetadataFetcher`, `ClientMetadata`, "Fetching a client's metadata document", error codes), `testing.md` (`HttpClientMetadataFetcherTest`, `FakeClientMetadataFetcher`), `patterns/authentication.md`, `patterns/tracing.md` and `patterns/testing.md`:

- Port: `ClientMetadataFetcher.fetch(url: ClientIdentifier): ClientMetadata`, and `ClientMetadata` (`clientId`, `clientName?`, `redirectUris`, `tokenEndpointAuthMethod?`), in `core/application/port/`. `IdentityErrors.OAUTH_CLIENT_UNREADABLE`.
- Adapter, in `adapter/agent/`: `HttpClientMetadataFetcher`, through Spring's `RestClient` (for the outgoing call's span) on Apache HttpClient 5, declared as a direct dependency, its version from Spring Boot's BOM.
  - The URL must be `https`, on port 443 (or none), with no user info; otherwise refused without a call.
  - `CheckedDns`, Apache's `DnsResolver`: resolves the host once and answers its addresses only when `RefusedAddresses` (the list in `application.md`, IPv4-mapped and -compatible checked as IPv4) refuses none; the connection then dials only those. TLS keeps the host's name.
  - No redirects, retries, cookies, compression, kept connections or system proxy. 5 seconds in all: connect and read timeouts, and each request cancelled at 5 s from when it's made. The body is read up to 5 KB + 1 byte; over 5 KB, a content type other than `application/json`, or a non-2xx status, is refused.
  - Reads `client_id`, `client_name`, `redirect_uris`, `token_endpoint_auth_method`, ignoring the rest.
  - Every failure throws `Refused(identity.oauth_client.unreadable)`. Each fetch is recorded by `OutsideCalls` as `client-metadata`.
  - The resolver, the address check, the trusted certificates and the https port are injectable, so the adapter test reaches WireMock on loopback and its port (agreed with the user).
- Test fake: `FakeClientMetadataFetcher` (`serve`, `fail`, `fetchesOf`), `@TestComponent @Primary`, imported by `IdentityFixtures`.
- Tests: `HttpClientMetadataFetcherTest` against WireMock over https; `RefusedAddressesTest`.
- Docs: `application.md`, `testing.md`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: Apache HttpClient 5, because the fetcher has to dial the exact address it checked (no DNS rebinding) and Java's `HttpClient` has no DNS hook; OkHttp was the alternative, but Spring dropped its OkHttp request factory and Boot manages httpclient5's version. Only this adapter uses it; the Resend adapter keeps its engine.
- Agreed with the user: `fetch` takes a `ClientIdentifier`; the adapter test injects the address check and the https port to reach WireMock on loopback, instead of a resolver answering a public address. `testing.md` says so.
- The 5-second limit on the whole fetch: Apache has no overall deadline, only per-connect and per-read timeouts, so an answer trickling in a byte at a time could outlast them. `DeadlineRequestFactory` overrides Spring's `postProcessHttpRequest` hook and cancels each request 5 s after it's made (`CompletableFuture.delayedExecutor`, no executor to own); cancelling closes the connection wherever it is. A cancel landing after the fetch finished is a no-op, as no connection is kept.
- 5 KB is 5,120 bytes. `application.md` says so.
- The outside call is service `client-metadata`, operation `fetch`; the doc named only `client-metadata`. A URL refused before any call (wrong port, user info, a registered id) isn't recorded, since nothing was called.
- Agreed with the user: `::ffff:0:0/96` is dropped from `application.md`'s list of refused ranges. A mapped address is turned into IPv4 before the check (Java does it too), so the range could never match; its IPv4 form is checked instead.
- A missing `client_id`, or a field of the wrong type (`client_name: 1`, `redirect_uris: "…"`), makes the document unreadable; a missing or `null` `redirect_uris` is read as none, for `ClientResolver` (LUME-299) to refuse.
- A test-only keystore, `src/test/resources/tls/agent-test.p12` (a self-signed EC certificate for `agent.test`, password `lume-test`), serves WireMock's https and is what the test client trusts, since WireMock's own certificate names no host. It lets a test check TLS against the URL's host.
- From review: the DNS lookup is bounded by the 5 seconds too. It runs on a virtual thread of its own, since a blocking lookup can't be interrupted, and is left to finish. The pool allows 1,000 connections in total and per route, so fetches stalled on slow sites can't make others wait for a lease: connections are never kept, so the pool only caps concurrency. An address refused by `CheckedDns` (`RefusedAddress`) isn't recorded as an outside call, since nothing was called; a slow or failed lookup still is.
- Comments were cut to the one that says why the lookup runs on its own thread, at the user's request.
- Reviewed by a fresh reviewer over three rounds; every point settled, fixed in later commits.
- The tests were checked against their mutations: removing the cancel, following redirects, dropping or weakening (`any` to `all`) the address check, unbounding the lookup, Apache's default pool, and recording a refused address each fail a test.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/118
<!-- SECTION:FINAL_SUMMARY:END -->
