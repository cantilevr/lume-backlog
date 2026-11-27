---
id: LUME-19
title: 'platform: refusals, JSON and the spec'
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-27T16:20:00Z'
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
- [x] #1 Each refusal kind in platform/error/errors.md answers with its status and a problem details body with its code; a malformed body answers 400 with the fields at fault
- [x] #2 JSON is read and written as platform/web/json.md says
- [x] #3 springdoc generates the spec with each endpoint's @Refuses codes, and a test fails when the committed openapi.json differs from it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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

- `ProblemHandlerTest` checks each refusal kind's status, body and `Retry-After` by calling the handler's `refusal` directly. `toProblem` stays private.
- The same test covers what Spring does while reading a request, through HTTP. It uses a controller in the test sources, outside the scanned package and imported only by that test, with three endpoints: a `POST` with a typed body, a `GET` with a UUID path value, and one that throws.
- The JSON rules and the spec's enums were checked while building, then those tests were dropped (see notes).

**Left to the tasks that bring the types:**

- `Module` and `Language` in JSON come with LUME-20, which adds them.
- `Change` and `Fields.change` come with LUME-71.
- `Fields` comes with the first request that builds value types.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Choices agreed with the user:**
  - the refusal kinds tested by calling the handler directly, in `ProblemHandlerTest`, with `toProblem` private. The test controller has only the three endpoints that need HTTP;
  - codes as `const val` strings;
  - `request.field.unknown` and `request.field.malformed` for a field's entry;
  - the web tests kept, though `JsonTest` and `RefusesTest` were later dropped at the user's request;
  - `/v3/api-docs` off in production.
- **`Fields` isn't here.** Its `field(name, build)` can't return a `T` when the build fails without a holder type or `!!`, and its shape is best set by its first caller. That's the first request that builds value types, LUME-46 or LUME-71. errors.md's diagram still shows it.
- **`TryLater`'s status follows its code:** 503 for `server.unavailable`, the one server-side code, and 429 for anything else. errors.md said only "429 or 503".
- **`type` is left out:** Spring 7 omits `type` when it's `about:blank`, which RFC 9457 reads the same way. `title` is the status's name, such as "Unprocessable Content"; requests.md's example said "Invalid request".
- **A missing field** of a non-null type is a 400 `request.malformed` with that field as `request.field.malformed`. Jackson reports it as a mismatched input. A field a value type requires gets that type's `.required` code once `Fields` exists.
- **`ProblemHandler` split in two** to keep within detekt's limits: `Problems` builds the response, and `Allow` is added by `Problems.allowing`, only for the 405.
- **Spec settings:**
  - springdoc's own generic error responses are off (`springdoc.override-with-generic-response: false`), so every error response is ours.
  - springdoc drops schemas nothing refers to, so `Problem` and `FieldError` appear in `openapi.json` with the first endpoint. Today's file has no paths.
- **`info.version` is `0.0.0`.** LUME-21 computes the real version from oasdiff against the latest release.
- **Rewriting the spec:** `./gradlew test -PwriteOpenApi` writes `openapi.json`. `openapi.json` is an input of `test`, so editing it reruns the test.
- **Checked while building, then the tests were dropped at the user's request:**
  - `JsonTest`: a value class round-trips as a plain string, an `Instant` is written in UTC with `Z` (`+01:00` in, `Z` out), and a `null` field is written, not left out.
  - `RefusesTest`: an endpoint's `default` response lists its `@Refuses` codes, then `SharedErrors`', under `allOf: [Problem, {code: enum}]`. An endpoint without `@Refuses` lists only the machinery's. `Problem` and `FieldError` are in the components.
  - Both passed before removal, in `b668ff5`.
- **A stale spec fails:** with `openapi.json` edited by hand, `OpenApiTest` failed, and it passed once restored.
- **CI's first run failed** on one line over 100 columns that ktlint hadn't wrapped. detekt's cached plain task hid it locally. It was fixed in `f184660`.
- **Left to the tasks that bring the types:**
  - `Module` and `Language` in JSON come with LUME-20, which adds them.
  - `Change` and `Fields.change` come with LUME-71.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/4
<!-- SECTION:FINAL_SUMMARY:END -->
