---
id: LUME-296
title: 'identity: lume''s OAuth metadata'
status: To Do
assignee: []
created_date: '2026-12-18T23:00:30Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-290
type: feature
project: lume-api
ordinal: 241000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from identity `web.md` (`OAuthMetadataController`, `OAuthIssuer`, the two documents),
`security.md` (`/.well-known/...` takes no credentials), `docs/configuration.md` (`lume.oauth.issuer`,
`lume.oauth.connect-url`, set in production by LUME-282 and in Console's and lume-cellar's end-to-end compose
files by LUME-283 and LUME-284). Slice 0 lands first, since Console's and lume-cellar's `e2e/api-version.sh` take
the highest API tag from any branch. The API's own `scripts/check-image.sh` starts the image, so it
gains `LUME_OAUTH_ISSUER` and `LUME_OAUTH_CONNECTURL` here. The metadata names the revocation endpoint, which arrives in slice 2 (LUME-316);
until then it answers 404, which agents treat as revocation being optional.

The class diagram it carries:

```mermaid
classDiagram
  class OAuthMetadataController {
    +GET /.well-known/oauth-authorization-server
    +GET /.well-known/oauth-protected-resource/mcp
  }
  class OAuthIssuer {
    <<configuration>>
    +String issuer
    +String connectUrl
    +String resource
  }
  OAuthMetadataController ..> OAuthIssuer
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `/.well-known/oauth-authorization-server` answers RFC 8414's document: the issuer; the authorize, token, registration and revocation endpoints; `code` only; `authorization_code` and `refresh_token` as `grant_types_supported`; S256 only; `none` as the token and revocation endpoints' auth methods; `authorization_response_iss_parameter_supported`; and `client_id_metadata_document_supported`
- [ ] #2 `/.well-known/oauth-protected-resource/mcp` answers RFC 9728's: the resource `<issuer>/mcp` and its authorization server
- [ ] #3 The API doesn't start unless the issuer and the connect page are absolute `https` URLs with no query or fragment, or `http` on a loopback host; the image check still starts it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
