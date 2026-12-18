---
id: LUME-285
title: 'platform: rate limits for people and anonymous callers'
status: To Do
assignee: []
created_date: '2026-12-18T22:59:58Z'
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
- [ ] #1 A person over 600 requests a minute, across every account, is refused with 429 `request.too_many`, `retryAfter` in `params` and `Retry-After` in seconds; another person isn't
- [ ] #2 An anonymous caller over 120 a minute from one `CF-Connecting-IP` is refused the same way; an IPv6 address counts by its /64; a request without the header, and one to `/oauth/token` or `/oauth/revoke`, isn't counted by address
- [ ] #3 A 429 on `/oauth/...` answers `{"error": "temporarily_unavailable"}` with `Retry-After`, not a problem
- [ ] #4 Each refusal counts in `lume.limit.refused`, tagged with its rule; the management port isn't counted
- [ ] #5 Callers not seen for two windows are forgotten, every minute
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
