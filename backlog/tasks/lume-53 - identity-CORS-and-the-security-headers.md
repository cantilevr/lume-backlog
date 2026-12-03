---
id: LUME-53
title: 'identity: CORS and the security headers'
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-03T17:00:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-52
type: feature
project: lume-api
ordinal: 53000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-api docs/modules/identity/security.md, configuration.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A request from `lume.web.allowed-origin` passes CORS with credentials, for GET, POST, PUT, PATCH and DELETE, sending Content-Type and Idempotency-Key, and reads Lume-Trace-Id and Retry-After from the answer; a request from any other origin doesn't
- [x] #2 Every response carries the security headers in modules/identity/security.md's table
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `AllowedOrigin`, a `@ConfigurationProperties("lume.web")` class in `adapter/security/`, holds `lume.web.allowed-origin`; the API doesn't start without it, as with `ApiKeyHash`.
- `SecurityConfig` sets CORS on the everything-else chain only, from `security.md`'s table: the one origin, credentials, `GET`, `POST`, `PUT`, `PATCH`, `DELETE`, the request headers `Content-Type` and `Idempotency-Key`, the exposed headers `Lume-Trace-Id` and `Retry-After`, and a 10-minute preflight cache. The admin chain gets no CORS, so no browser origin can call `/admin/...`.
- Both chains send exactly the security headers in `security.md`'s table, with Spring's defaults off. HSTS is sent by Cloudflare.
- A request from any other origin gets Spring's own 403, which isn't a problem details response; a browser can't read it.
- The test configuration sets `lume.web.allowed-origin`. `CorsTest` and `SecurityHeadersTest` are web tests against the real chains.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: CORS on everything else only, not on `/admin/...`; Spring's default 403 for another origin, noted as the one answer that isn't problem details; the API doesn't start without `lume.web.allowed-origin`.
- `AllowedOrigin` is injected into `SecurityConfig`'s constructor rather than into `everythingElseChain`, which would have had six parameters (detekt's `LongParameterList`); the chain's signature stays as `security.md` draws it.
- Spring's own `Cache-Control` writer sends `no-cache, no-store, max-age=0, must-revalidate`, plus `Pragma` and `Expires`; the table says `no-store`, so it's our own `HeaderWriter` with every default off. Agreed after review: it replaces a controller's own `Cache-Control` (Spring's writers back off when one is set), so no answer is ever cached.
- Agreed after review: `lume.web.allowed-origin` must be one origin (`http` or `https`, a host, an optional port, no path); `*` would start the API and then fail every credentialed request with a 500, and a bare host or a list would refuse every request.
- Agreed after review: `Lume-Occurred-At` stays out of the CORS table, though `offline.md` says any command can carry it; it's for the offline device apps, which don't go through CORS. Revisit if a browser client ever needs it.
- `Idempotency-Key` is a constant in `SecurityConfig`, since `CallFilter`'s is private; the trace header is `TraceIdFilter.HEADER`, from the open `platform` module.
- A preflight from Console asking for a method outside the table gets a 403. One asking for some headers outside the table gets a 200 that lists only the table's headers, so the browser doesn't send the request; only when none of the requested headers is allowed does it get a 403. `security.md` says so.
- The management port runs the everything-else chain too, so the headers and CORS apply there; probes and scrapes send no `Origin`.
- Production already sets `lume.web.allowed-origin` in `lume-infra`'s `values.yaml`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/35
<!-- SECTION:FINAL_SUMMARY:END -->
