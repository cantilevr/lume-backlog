---
id: LUME-48
title: The clients' mutator, and Retry-After only on a 429
status: In Review
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-03T01:30:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-47
type: chore
project: lume-api
ordinal: 48000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: lume-api docs/modules/platform/web/openapi.md "The clients", docs/modules/platform/error/errors.md, docs/patterns/requests.md, docs/patterns/commands.md, docs/modules/platform/command/dispatcher.md

Agreed in chat on 2026-12-03, and not yet in those docs: the pull request changes them first.

- The mutator lives in `clients/mutator/`, and both packages export it with `LumeApiError`, `isRefusal` and `codeOf`. An app calls `configure({ baseUrl, headers, retries, timeoutMs })` once at startup: Console with `VITE_API_URL`, `lume-cli` with its address and its API key header.
- The generated functions return the data itself (Orval's `includeHttpResponseReturnType: false`), since every answer but a 2xx throws. Failures are thrown, not returned as results, as TanStack Query expects.
- The mutator alone decides when to retry. It retries no answer, 502, 503, 504, 409 `command.in_progress` and 409 `account.invite.in_progress`, with the same Idempotency-Key, waiting 250 ms, 1, 2 then 4 seconds (4 retries, 5 attempts in all), each wait a random value between half and all of it. It ignores `Retry-After`. Out of retries, no answer or a 502, 503 or 504 throws `client.api.unreachable`, with the status when there was one.
- A 429 is never retried: it goes to the app, with `params.retryAfter`, so `retry: false` is only for unusual cases. 30 seconds per attempt, with no limit on the whole call. An answer that isn't a problem response throws `client.api.unexpected`, with its status. A call its caller cancels stops at once and rethrows the cancellation as it is. `lume-cli`'s admin client behaves the same.
- `codeOf(issue, schema)`: `scripts/extras.ts` writes, for each request schema, each field's value type from the spec's `$ref`s, so `codeOf(issue, schemas.InviteOwnerBody)` gives `identity.person.name.too_long` for `person.name`. A field with no value type gives `request.field.malformed`.
- The API sends `Retry-After` only with a 429. `Conflict` loses its `retryAfter`, and the command log's stored refusal loses `retryAfterMillis` (pre-prod: no stored rows to keep). `server.unavailable` and `isServerSide` go: `TryLater` is a 429 only, and the API never answers 503 itself. A Postgres failure stays a 500 `server.error`. A 503 for a service the API depends on comes back with LUME-73, for R2.

```mermaid
classDiagram
  class Refusal {
    <<sealed>>
    +ErrorCode code
    +Map params
  }
  class Conflict
  class TryLater {
    +Duration retryAfter
  }
  Refusal <|-- Conflict
  Refusal <|-- TryLater
  note for Conflict "409, no Retry-After"
  note for TryLater "429, with Retry-After"
```

Docs to update in lume-console: docs/patterns/data.md (the client never retries a 429; calls return the data itself), docs/pages/sign-in.md (asking for a link no longer needs `retry: false`), docs/patterns/forms.md and docs/patterns/errors.md (`codeOf(issue, schema)`; `client.api.unexpected`; 502 and 504 count as no answer).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every request is sent with `credentials: 'include'`, and every request that changes something sends an Idempotency-Key, a UUIDv7, reused on its retries
- [ ] #2 No answer, 502, 503, 504, 409 command.in_progress and 409 account.invite.in_progress are retried, waiting 250 ms, 1, 2 then 4 seconds, each a random value between half and all of it; Retry-After is ignored; a 429 and any other answer are never retried; 30 seconds per attempt; `retry: false` turns it off
- [ ] #3 A refusal throws LumeApiError with status, code, params, fields and traceId; no answer throws it with code client.api.unreachable and the cause; an answer that isn't a problem response throws it with code client.api.unexpected
- [ ] #4 codeOf(issue, schema) turns a Zod failure into its lume code, and isRefusal(error, code) accepts only known codes
- [ ] #5 The API sends Retry-After only with a 429, so a 409 command.in_progress comes without it; server.unavailable is gone, and TryLater is a 429 only
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
The mutator every generated call goes through, plus the API sending `Retry-After` only with a 429. The design was agreed in chat and is written on LUME-48. The docs change first, then the code.

- **Docs first**:
  - `docs/modules/platform/web/openapi.md`, "The clients": `clients/mutator/`, `configure`, calls return the data itself, the retry table (no answer, 502, 503, 504, both 409s; 250 ms, 1, 2, 4 s, jittered; `Retry-After` ignored; 429 never retried), `client.api.unreachable` / `client.api.unexpected`, cancellation, `codeOf(issue, schema)`.
  - `docs/modules/platform/error/errors.md`: the class diagram without `Conflict.retryAfter`; `TryLater` a 429 only; `server.unavailable` gone.
  - `docs/patterns/requests.md`, `docs/patterns/commands.md`, `docs/modules/platform/command/dispatcher.md`, `docs/modules/platform/command/command-log.md`, `docs/modules/platform/testing/testing.md`.
- **API**:
  - `Conflict` loses `retryAfter`; `CommandClaims` throws `command.in_progress` without it.
  - `CommandJson.StoredRefusal` loses `retryAfterMillis`.
  - `TryLater` always answers 429; `isServerSide` and `SERVER_UNAVAILABLE` go, so the specs' code enums lose `server.unavailable`.
  - `LeakingController.busy` and `TraceIdTest`'s 503 test go. The 500 test still covers a 5xx's trace id.
- **The mutator** (`clients/mutator/`, TypeScript, Orval's `mutator` option in both targets, with `includeHttpResponseReturnType: false`):
  - `configure({ baseUrl, headers, retries, timeoutMs })`, module state, defaulting to the contract's values.
  - `lumeFetch(url, init)`: `credentials: 'include'`. For any method but GET and HEAD, an `Idempotency-Key`, a UUIDv7 (the `uuid` package's `v7`), made once per call and kept across its retries. Each attempt gets the caller's signal and its own timeout.
  - Retries no answer (a network error or the timeout), 502, 503, 504, 409 `command.in_progress` and 409 `account.invite.in_progress`, waiting `random(d/2, d)` for d in 250 ms, 1, 2, 4 s. `retry: false` in the call's options turns it off. The caller's own abort stops at once and is rethrown as it is.
  - `LumeApiError`: `status`, `code`, `params`, `fields` and `traceId` from a problem response and `Lume-Trace-Id`. `client.api.unreachable` (with `cause`, and the status for a 502, 503 or 504) once retries run out. `client.api.unexpected` for an answer that isn't `application/problem+json`.
  - `isRefusal(error, code)`, with `code` typed as the spec's `RefusalCode` or the client's own codes.
  - `codeOf(issue, schema)`: `scripts/extras.ts` also writes `fieldsOf`, each request body's field paths (array indices as `[]`) to their value type's schema name, from the spec's `$ref`s.
  - Each package's `src/index.ts` exports `configure`, `LumeApiError`, `isRefusal` and `codeOf`.
- **Tests** (vitest, the mutator against a stubbed `fetch` with fake timers), and the API side by updating `ProblemHandlerTest`, `CommandJsonTest` and `CommandLogTest`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The mutator is a private workspace package, `@cantilevr/lume-api-mutator` (`clients/mutator/`), holding the `uuid` dependency; both clients depend on it with `workspace:*`. Orval imports it by path. Bundling it into the published packages is LUME-49's.
- `configure` replaces the settings with the defaults plus what it's given, so calling it twice doesn't keep the first call's values.
- Each attempt's timeout is the mutator's own `setTimeout` and `AbortController`, combined with the caller's signal through `AbortSignal.any`, rather than `AbortSignal.timeout`, so fake timers drive it in the tests.
- A 502, 503 or 504 is retried by its status, whatever its body; one with a problem body is treated the same, since the API never answers 503 itself now.
- The trace id comes from `Lume-Trace-Id` first, then the body's `traceId`.
- `codeOf` only finds an empty field from the issue's `input`, which Zod adds only with `reportInput: true`: without it, an empty email reads as `email.invalid`. `openapi.md` says an app parses with it. Without `input`, a missing field (`invalid_type`) still reads as `required`.
- Zod reports a field whose value matches no option of a nullable union as `invalid_union`; `codeOf` reads the non-null option's issue, so a wrong type gives `request.field.malformed` and a too-long name its `too_long`.
- `fieldsOf` covers request bodies only, `<Operation>Body`, as Orval names their schemas; path and query parameters have no value types yet.
- Jittered waits are rounded to whole milliseconds.
- `isRefusal` also throws at runtime on a code the client doesn't know, for callers without the types.
- The specs drop `server.unavailable` from every operation's codes (`openapi-admin.json` rewritten with `-PwriteOpenApi`).
<!-- SECTION:NOTES:END -->
