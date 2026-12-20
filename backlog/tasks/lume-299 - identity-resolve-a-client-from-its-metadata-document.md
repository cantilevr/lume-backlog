---
id: LUME-299
title: 'identity: resolve a client from its metadata document'
status: Done
assignee: []
created_date: '2026-12-18T23:00:39Z'
updated_date: '2026-12-20T03:22:00Z'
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
- [x] #1 A registered client is read as saved; a client named by a document URL is fetched at most once a day, its name and redirect URIs taken from the document
- [x] #2 A document whose `client_id` isn't its own URL, that has no `redirect_uris`, or that names an auth method other than `none`, is refused as `identity.oauth_client.unreadable`
- [x] #3 When a fetch fails, a copy under 30 days old serves; with none, the client is `identity.oauth_client.unreadable`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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
- The resolver's test saves copies fetched at past moments (`ClientRows.upsertDocument` with `fromDocument` at `now - age`) instead of moving `TestClock`, so it needn't be `@Isolated`.
- A refreshed copy is the saved client refreshed in memory: same id, nothing written (a test checks the row is unchanged). `refresh` checks the count before changing anything, so a copy served after a refused refresh is never half-changed.
- `ResolvedClient` sits in `service/`, beside the resolver, as `application.md` draws it.
- From review: `redirectUris.isNotEmpty()` stays in the resolver though `checkRedirectCount` would also refuse none, since "no `redirect_uris`" is the resolver's own rule (AC #2), not a side effect of another code; `refresh` keeps its `METADATA_DOCUMENT` precondition, as the domain's methods state theirs, now tested and in `domain.md`.
- Reviewed by a fresh reviewer over two rounds; every point settled, fixed in later commits.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/119
<!-- SECTION:FINAL_SUMMARY:END -->
