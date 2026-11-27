---
id: LUME-19
title: 'platform: refusals, JSON and the spec'
status: In Progress
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-27T15:30:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-18
type: feature
project: lume-api
ordinal: 19000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-api docs/modules/platform/error/errors.md, web/json.md, web/openapi.md; patterns/requests.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Each refusal kind in platform/error/errors.md answers with its status and a problem details body with its code; a malformed body answers 400 with the fields at fault
- [ ] #2 JSON is read and written as platform/web/json.md says
- [ ] #3 springdoc generates the spec with each endpoint's @Refuses codes, and a test fails when the committed openapi.json differs from it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From LUME-19, `docs/modules/platform/error/errors.md`, `docs/modules/platform/web/json.md`, `docs/modules/platform/web/openapi.md` and `docs/patterns/requests.md` (Errors).

Agreed with the user before starting:

- Error codes are `const val` strings, so `@Refuses(NAME_TOO_LONG)` works as the docs write it.
- A field's entry in a body error gets `request.field.unknown` or `request.field.malformed`.
- The web tests use a controller in the test sources and stay as tests.

**Errors**, in `platform.error`:

- `ErrorCode` is a value class over the key. It refuses a key that isn't lowercase dotted segments.
- `SharedErrors` holds the machinery's codes from errors.md as `const val`s, plus the two new field codes.
- `Refusal` is a sealed exception with `code` and `params`. Its kinds:
  - `Refused`: 422.
  - `Invalid`: 422, `request.invalid`, with its `FieldError`s.
  - `NotFound`: 404.
  - `NotAllowed`: 403.
  - `Conflict`: 409, with `Retry-After` when it has a time.
  - `TryLater`: 503 for `server.unavailable`, 429 for any other code, always with `Retry-After`.
- `ProblemHandler`, a `@RestControllerAdvice`, writes RFC 9457 problem details with `code` and `params`, and `errors` when there are fields. It also answers Spring's own failures with the machinery's codes:
  - invalid JSON: 400 `request.malformed`;
  - a value of the wrong type: 400 `request.malformed`, with each field at fault as `request.field.malformed`;
  - an unknown field: 422 `request.invalid`, with that field as `request.field.unknown`;
  - an unknown path: 404 `request.route_unknown`;
  - a wrong method: 405 `request.method_not_allowed`;
  - a body that isn't JSON: 415 `request.unsupported_type`;
  - anything else: 500 `server.error`, logged, with no detail sent.

**JSON**, configured once:

- Jackson 3's Kotlin module, with unknown properties refused and `null`s always written.
- Value classes are read and written as their plain value. Moments are ISO 8601 in UTC. Names are camelCase.

**The spec:**

- springdoc (`springdoc-openapi-starter-webmvc-api`, 3.2.x) generates it.
- `@Refuses(vararg codes)` goes on a controller method. An `OperationCustomizer` gives each operation a `default` error response. Its schema is `Problem`, with `code` as an enum of that method's codes plus the machinery's.
- `openapi.json` is committed at the repo root. `OpenApiTest` boots the app, reads `/v3/api-docs`, and fails when the committed file differs. `./gradlew test -PwriteOpenApi` rewrites the file instead.
- The spec's `servers` and `info` are fixed, so it doesn't change with the port.

**Tests:**

- A controller in the test sources, outside the scanned package and imported only by the web tests, throws each refusal kind, echoes a typed body, and carries one `@Refuses`.
- The web tests check each status, body and `Retry-After`, the JSON rules, and that endpoint's enum in the spec.

**Left to the tasks that bring the types:**

- `Module` and `Language` in JSON come with LUME-20, which adds them.
- `Change` and `Fields.change` come with LUME-71.
- `Fields` comes with the first request that builds value types.
<!-- SECTION:PLAN:END -->
