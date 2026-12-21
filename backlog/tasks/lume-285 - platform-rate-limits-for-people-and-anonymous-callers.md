---
id: LUME-285
title: 'platform: rate limits for people and anonymous callers'
status: Done
assignee: []
created_date: '2026-12-18T22:59:58Z'
updated_date: '2026-12-21T18:29:00Z'
labels:
  - agents
milestone: m-4
dependencies: []
type: feature
project: lume-api
ordinal: 230000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Agents, The edges, the limits and the terms.

Built from `modules/platform/limits/limits.md` (the rules `PEOPLE` and `ANONYMOUS`, `LimitFilter`,
counting, over the limit, the sweep), `docs/configuration.md` (`lume.limits.people-per-minute`,
`anonymous-per-minute`, `sweep-cron`), `patterns/metrics.md` (`lume.limit.refused`),
`modules/platform/error/errors.md` (`request.too_many`). `AGENTS`, `CLIENT_REGISTRATIONS` and
`AGENT_REFRESHES` come with the tasks that take them (LUME-291, LUME-297, LUME-315).

The class diagram it carries:

```mermaid
classDiagram
  class LimitRule {
    <<enum>>
    PEOPLE
    ANONYMOUS
    +Duration window
  }
  class LimitKey {
    +LimitRule rule
    +String key
  }
  class RateLimits {
    <<component>>
    +take(rule, key) Duration?
    +sweep()
  }
  class LimitSettings {
    <<configuration>>
    +Int peoplePerMinute
    +Int anonymousPerMinute
    +limitOf(rule) Int
  }
  class LimitFilter {
    +doFilter(request, response, chain)
  }
  class ClientAddress {
    <<object>>
    +of(request) String?
  }
  RateLimits ..> LimitSettings
  RateLimits ..> LimitKey
  LimitFilter ..> RateLimits : takes one call
  LimitFilter ..> CurrentCall : reads the actor
  LimitFilter ..> ClientAddress : the anonymous caller's
  LimitFilter ..> Problems : answers 429
```

Docs to update: doc-5, the API: requests are limited per person and per address.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A person over 600 requests a minute, across every account, is refused with 429 `request.too_many`, `retryAfter` in `params` and `Retry-After` in seconds; another person isn't
- [x] #2 An anonymous caller over 120 a minute from one `CF-Connecting-IP` is refused the same way; an IPv6 address counts by its /64; a request without the header, and one to `/oauth/token` or `/oauth/revoke`, isn't counted by address
- [x] #3 A 429 on `/oauth/...` answers `{"error": "temporarily_unavailable"}` with `Retry-After`, not a problem
- [x] #4 Each refusal counts in `lume.limit.refused`, tagged with its rule; the management port isn't counted
- [x] #5 Callers not seen for two windows are forgotten, every minute
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `modules/platform/limits/limits.md`, `docs/configuration.md`, `patterns/metrics.md` and `modules/platform/error/errors.md`, in a new `platform.limits` sub-package:

- `LimitRule` (`PEOPLE`, `ANONYMOUS`, each with its window: a minute), `LimitKey(rule, key)`.
- `LimitSettings`, `@ConfigurationProperties("lume.limits")`: `peoplePerMinute` 600 and `anonymousPerMinute` 120 by default, `limitOf(rule)`.
- `RateLimits`: in memory, a sliding window per `LimitKey` (this window's count plus the previous one's, weighted by how much of it is still within the last window). `take(rule, key)` counts the call and answers null, or doesn't count it and answers the wait until one more fits, rounded up to the second, at least one. `sweep()` drops keys unused for two windows; it is a job, `@Scheduled(cron = "${lume.limits.sweep-cron:0 * * * * *}")` with a ShedLock lock (`sweep-limits`, `lockAtLeastFor` 30s, as every-minute jobs do); tests set the cron to `-`.
- `ClientAddress.of(request)`: `CF-Connecting-IP`; an IPv4 address as is, an IPv6 address by its /64, text that isn't an address as its text, none without the header. Parsed with `InetAddress.ofLiteral`, which never resolves a name.
- `LimitFilter`, ordered right after `CallFilter`, reads the actor from `CurrentCall`: a `PersonActor` takes `PEOPLE` by person; the `AnonymousActor` with an address takes `ANONYMOUS`, but on `/oauth/token` and `/oauth/revoke`; admin and system pass. Over the limit: `Problems.answer` with 429 `request.too_many`, `retryAfter` in `params` and `Retry-After`, or on `/oauth/...` `{"error": "temporarily_unavailable"}` with `Retry-After`; and `lume.limit.refused` counted with its `rule`. Being a filter of the main context, it never sees the management port.
- `PlatformErrors.REQUEST_TOO_MANY`, in `all`, since any endpoint can answer it. `Problems.answer` gains `params` and `retryAfter`.
- Tests: `RateLimits` with the test clock (each rule's window, the sliding weight, the wait, the sweep); `ClientAddress`; a web test of the filter for each criterion, with low limits set in its properties, and the metric read from the management port.
- Docs: the jobs table gets the sweep; `platform`'s metrics doc gets `LimitFilter`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `sweep()` returns how many callers it forgot (`Int?`), so the job's line shows a count and the test can see it. The `limits.md` diagram says so.
- The window arithmetic is in whole milliseconds: with doubles, a wait of exactly 10 s came out as 10.0000001 s and rounded up to 11.
- `ClientAddress` parses with `InetAddress.ofLiteral`, which never looks up a name; an IPv6 key is its /64 written out, `2001:db8:1:2:0:0:0:0/64`.
- `Problems.answer` gained an overload taking a built `Problem` (with its `Retry-After`): detekt's five-parameter limit ruled out adding `params` and `retryAfter` to the existing one.
- A 429 on `/oauth/...` still leaves `request.too_many` on the request, so its request line shows the code like every refusal's. `limits.md` says so.
- `request.too_many` joins `PlatformErrors.all`, so every endpoint's spec lists it; `openapi.json` and `openapi-admin.json` are regenerated.
- Platform's tests can't import identity's sign-in fixtures, so the person cases call the `LimitFilter` bean directly with `CurrentCall` bound. The anonymous cases and the management port go through real HTTP.
- `LimitsConfig` binds `LimitSettings`, as `FilesConfig` does; it's in the diagram.
- Docs changed: `limits.md` (diagram, the sweep job, the OAuth line), the jobs table (Sweep limits), `observability/metrics.md` (`LimitFilter`), the `errors.md` diagram (`answer`).

- A limit under 1 used to make every call under its rule fail with a 500 (a division by zero), as review found. Agreed with the user: `LimitSettings` refuses it in `init`, as `AllowedOrigin` and `ApiKeyHash` check theirs, so the API doesn't start and the error names the setting. `limits.md` and `configuration.md` say so; `LimitSettingsTest` checks it.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/110
<!-- SECTION:FINAL_SUMMARY:END -->
