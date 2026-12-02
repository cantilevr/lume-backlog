---
id: LUME-42
title: 'identity: the admin key'
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-02T15:57:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-41
type: feature
project: lume-api
ordinal: 42000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: lume-api docs/patterns/authentication.md "The admin key", modules/identity/security.md, docs/configuration.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 /admin/... accepts a request whose X-Api-Key's SHA-256, in lowercase hex, equals `lume.admin.api-key-hash`, and answers 401 auth.required otherwise
- [x] #2 The key is refused everywhere outside /admin/...
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
`identity` declares its two Spring Security chains, in `identity/internal/adapter/security/`, as `modules/identity/security.md` lays out:

- `ApiKeyHash`: `@ConfigurationProperties("lume.admin")`, bound from `lume.admin.api-key-hash`. It must be exactly 64 lowercase hex characters; missing or malformed, the API refuses to start.
- `ApiKeyFilter`: on `/admin/...`, hashes `X-Api-Key` (SHA-256 of its UTF-8 bytes, as `lume-infra/bootstrap/make-api-secrets.sh` makes it), compares it with `ApiKeyHash` using `MessageDigest.isEqual`, and puts `ActorAuthentication(AdminActor)` in the security context. With no key, or a wrong one, it answers 401 `auth.required` through `Problems.answer`. It's built by `SecurityConfig`, not a `@Component`, so it isn't also registered as a servlet filter on every request.
- `SecurityConfig`:
  - The admin chain: `securityMatcher("/admin/**")`, ordered first, with `ApiKeyFilter`. A session cookie there is ignored.
  - The everything-else chain: a request sending `X-Api-Key` is refused with 401 `auth.required`. Otherwise it's anonymous, with the fallback's settings (no CSRF, stateless, no login or logout). `SessionFilter` comes with LUME-52, and CORS and the security headers with LUME-53.
- `platform`'s fallback chain, `SecurityDefaults.noCredentialsChain`, is removed: identity always declares its chains now. `NoProductGate` stays until `account` exists.
- Tests set a fixed test key's hash in `src/test/resources/config/application.yaml`. Web tests use a test-only controller under `/admin/fixture/...`:
  - the right key gives the admin actor;
  - a wrong key, or no key, gives 401;
  - the key on a non-admin path gives 401;
  - a malformed hash setting stops the context from starting.
- Out of scope: the admin OpenAPI group and its `X-Api-Key` security scheme, which come with the first admin endpoint (LUME-46).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: the key outside `/admin/...` is refused with 401, not ignored; a missing or malformed `lume.admin.api-key-hash` stops the API from starting; the platform fallback chain is removed.
- Not rate-limited: the key is 256 bits, so guessing it isn't a real risk.
- The non-admin filter is `StrayApiKeyFilter`, beside `ApiKeyFilter`, refusing any `X-Api-Key` whatever its value.
- `ApiKeyHash` takes the setting as nullable, so a missing setting fails on the same check as a malformed one, with one message naming `lume.admin.api-key-hash`.
- The fixed test key is `lume-test-admin-key` (`AdminKey` in `identity/testing`); `src/test/resources/config/application.yaml` holds its hash.
- A request sending `X-Api-Key` twice is judged by the first value. Agreed in review to leave it: the caller needs the real key either way.
- An async `/admin` endpoint would lose the actor on its redispatch, as `CallFilter` would; nothing is async yet. Worth settling with `SessionFilter` and live updates.
- `SecurityDefaults` no longer needs to run before Spring Boot's security auto-configurations, since it declares no chain any more.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/23
<!-- SECTION:FINAL_SUMMARY:END -->
