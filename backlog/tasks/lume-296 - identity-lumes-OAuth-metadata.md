---
id: LUME-296
title: 'identity: lume''s OAuth metadata'
status: Done
assignee: []
created_date: '2026-12-18T23:00:30Z'
updated_date: '2026-12-19T03:26:00Z'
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
- [x] #1 `/.well-known/oauth-authorization-server` answers RFC 8414's document: the issuer; the authorize, token, registration and revocation endpoints; `code` only; `authorization_code` and `refresh_token` as `grant_types_supported`; S256 only; `none` as the token and revocation endpoints' auth methods; `authorization_response_iss_parameter_supported`; and `client_id_metadata_document_supported`
- [x] #2 `/.well-known/oauth-protected-resource/mcp` answers RFC 9728's: the resource `<issuer>/mcp` and its authorization server
- [x] #3 The API doesn't start unless the issuer and the connect page are absolute `https` URLs with no query or fragment, or `http` on a loopback host; the image check still starts it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From identity `web.md` (OAuth and agents: `OAuthMetadataController`, `OAuthIssuer`, the authorization server's metadata), `security.md` (`/.well-known/...` takes no credentials) and `docs/configuration.md` (`lume.oauth.issuer`, `lume.oauth.connect-url`):

- `OAuthIssuer`, in `identity/internal/adapter/web/`: `@ConfigurationProperties("lume.oauth")`, reading `issuer` and `connect-url`, with `resource` the issuer and `/mcp`. The API doesn't start unless both are absolute `https` URLs with no query or fragment, or `http` on a loopback host, as `AllowedOrigin` refuses its setting.
- `OAuthMetadataController`, `@Hidden`, answering two fixed documents built once from `OAuthIssuer`, in snake_case: `AuthorizationServerMetadata` (RFC 8414, `web.md`'s table) and `ProtectedResourceMetadata` (RFC 9728: `resource`, `authorization_servers`, `bearer_methods_supported`, `resource_name`).
- The Konsist rule "every endpoint names the command or query it sends" skips `@Hidden` endpoints, which aren't in the spec `@Sends` writes the security of (agreed with the user); `conventions.md` and `platform/web/openapi.md` say so.
- Settings: the tests' `application.yaml` and `scripts/check-image.sh` gain the two settings.
- Tests: `OAuthIssuerTest` (the settings refused and taken) and `OAuthMetadataWebTest` (both documents, with no credentials).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The agents' chain arrives with LUME-304; until then `/.well-known/...` runs on the everything-else chain, which answers a request with no credentials as the `AnonymousActor`, as the agents' chain will.
- `@Sends` exemption, agreed with the user: the rule skips an endpoint that is `@Hidden` or whose controller is. `EndpointSendsRuleTest` checks it on a fixture. `web.md` now draws `AuthorizationServerMetadata` and `ProtectedResourceMetadata`, and says why the metadata endpoints carry no `@Sends`.
- `OAuthIssuer` sits in `adapter/web/`, where `web.md` draws it; `OAuthMetadataController` enables it. `BearerChallenge` (LUME-304) and `OAuthController` will read the same setting.
- The loopback hosts are `RedirectUri`'s: `localhost`, `127.0.0.1` and `[::1]`. Console's and lume-cellar's end-to-end issuer, `http://localhost:8080`, and production's values all pass.
- The issuer has no path, not even `/` (agreed with the user, from review): RFC 8414 and 9728 put an issuer-with-a-path's metadata under `/.well-known/.../<path>`, where nothing answers, and a trailing `/` doubles every address's slash. `connect-url` keeps its path. `web.md` and `configuration.md` say so.
- Reviewed by a fresh reviewer; every point settled: the issuer's path and trailing slash refused, and the Konsist rule's `@Hidden` check pulled into `isHidden()`.
- The image check sets `LUME_OAUTH_ISSUER=http://localhost:8080` and `LUME_OAUTH_CONNECTURL=http://localhost/connect`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/116
<!-- SECTION:FINAL_SUMMARY:END -->
