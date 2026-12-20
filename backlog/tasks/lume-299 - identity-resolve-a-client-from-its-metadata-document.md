---
id: LUME-299
title: 'identity: resolve a client from its metadata document'
status: In Progress
assignee: []
created_date: '2026-12-18T23:00:39Z'
updated_date: '2026-12-20T03:06:00Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-298
type: feature
project: lume-api
ordinal: 244000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from identity `application.md` (`ClientResolver`, `ResolvedClient`, `OAuthClientReader`),
`testing.md` (`FakeClientMetadataFetcher`). Its tests use the fake fetcher.

The class diagram it carries:

```mermaid
classDiagram
  class ClientResolver {
    <<service>>
    +resolve(clientId) ResolvedClient
  }
  class OAuthClientReader {
    <<ReadOnly>>
    +byClientId(clientId) OAuthClient? @OutsideAccount
  }
  class ResolvedClient {
    +OAuthClient client
    +Boolean fetched
  }
  ClientResolver --> OAuthClientReader : registered, or a document under a day old
  ClientResolver --> ClientMetadataFetcher
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A registered client is read as saved; a client named by a document URL is fetched at most once a day, its name and redirect URIs taken from the document
- [ ] #2 A document whose `client_id` isn't its own URL, that has no `redirect_uris`, or that names an auth method other than `none`, is refused as `identity.oauth_client.unreadable`
- [ ] #3 When a fetch fails, a copy under 30 days old serves; with none, the client is `identity.oauth_client.unreadable`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From identity `application.md` (OAuth's services and ports: `ClientResolver`, `ResolvedClient`, `OAuthClientReader`), `domain.md` (`OAuthClient`), `testing.md` (`FakeClientMetadataFetcher`), `use-cases/start-authorization.md` and `patterns/testing.md`:

- Domain, `OAuthClient`: `isStale(now)` (fetched a day ago or more), `isServable(now)` (fetched under 30 days ago: a copy that may still serve when a fetch fails), `refresh(name, redirectUris, now)` (new name and redirect URIs, `fetchedAt` now; name, redirect URIs and `fetchedAt` become privately settable). Constants `STALE_AFTER` (1 day) and `SERVES_STALE` (30 days).
- `OAuthClientReader`, `@Transactional(readOnly = true) @OutsideAccount byClientId(clientId)`, over `OAuthClientRepository.findByClientId`.
- `ClientResolver` (`@Service`, no transaction of its own) with `ResolvedClient(client, fetched)`, `resolve(clientId: ClientIdentifier)`:
  - a registered id: read as saved; none is `identity.oauth_client.unknown`.
  - a document URL: the saved copy when it isn't stale (`fetched = false`); otherwise `ClientMetadataFetcher.fetch`, then the document is checked — `client_id` exactly its URL, at least one redirect URI, `token_endpoint_auth_method` `none` or missing — and built into a client: `ClientName.orHostOf(name, url)`, each `RedirectUri.of`, `fromDocument` for a new one or `refresh` on the saved copy (`fetched = true`). Any failure there, the fetch's or a value's, is `identity.oauth_client.unreadable`.
  - when it fails and the saved copy is servable, the copy (`fetched = false`); with none, unreadable.
  - writes nothing.
- Tests: `OAuthClientTest` for `isStale`, `isServable`, `refresh`; `ClientResolverTest` (Spring context, Postgres, `FakeClientMetadataFetcher`, `TestClock`) for each acceptance criterion.
- Docs: `domain.md` (`isServable`, the 30 days), `application.md` (the resolver's refusals, the copy serving on any failure).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: a document whose redirect URIs or name fail the domain's checks (not https/loopback, over 10, a bad name) is `identity.oauth_client.unreadable`, not their own codes.
- Agreed with the user: a copy under 30 days old serves on any failure of the new document, refused content as well as a failed fetch.
- Agreed with the user: the 30 days live on `OAuthClient` (`SERVES_STALE`, `isServable(now)`) beside `isStale`.
<!-- SECTION:NOTES:END -->
