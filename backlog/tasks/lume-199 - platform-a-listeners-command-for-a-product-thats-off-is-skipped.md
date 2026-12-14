---
id: LUME-199
title: 'platform: a listener''s command for a product that''s off is skipped'
status: Done
assignee: []
created_date: '2026-12-14T19:53:46Z'
updated_date: '2026-12-14T21:07:00Z'
labels:
  - cellar
milestone: m-2
dependencies:
  - LUME-198
type: feature
project: lume-api
ordinal: 158000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Languages, Choose and remove languages.

Built from platform `command/dispatcher.md` (line 85: "skipping a listener's command quietly"), `event/events.md` (Listening's outcomes) and `patterns/tenancy.md` (lines 130-131). `Admission` still refuses with `product.off`; `Listening` counts that refusal as handled, as it does `command.already_done` and `command.id_reused`: the delivery is completed and written at INFO, not WARN. A3's listener is the first for a product, so this path runs for the first time.

```mermaid
classDiagram
  class Admission {
    +admit(permission, input)  product.off for a product that's off, a job's call excepted
  }
  class Listening {
    <<Aspect>>
    -ALREADY_HANDLED  command.already_done, command.id_reused, product.off
    -levelFor(refusal, attempt) Level
  }
  Listening ..> Admission : through the Dispatcher
```

```mermaid
sequenceDiagram
  autonumber
  participant M as Modulith registry
  participant Ls as Listening
  participant L as A listener
  participant D as Dispatcher
  participant A as Admission
  M->>Ls: deliver(event)
  Ls->>L: on(event), as the SystemActor
  L->>D: send(command)
  D->>A: admit(permission, command)
  A-->>D: product.off, the account has the product off
  D-->>L: refusal
  L-->>Ls: refusal
  Ls->>Ls: skipped, written at INFO with its code
  Ls-->>M: completed
```

Docs: lume-api platform `event/events.md` (line 89: `product.off` among the refusals written at INFO).

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A listener's command for a product the account has off runs nothing, and its delivery completes, written at INFO with `product.off`, never WARN.
- [x] #2 A request's command for a product that's off is still refused with 403 `product.off`.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From platform `command/dispatcher.md` ("skipping a listener's command quietly"), `event/events.md` (Listening's outcomes) and `patterns/tenancy.md` (Products):

- `Admission` doesn't change: it still refuses a product's command with `product.off` when the account has the product off, whoever sends it, a job excepted.
- `Listening` adds `product.off` to `ALREADY_HANDLED`, beside `command.already_done` and `command.id_reused`, so on the first attempt it is written at INFO, not WARN. It is already `skipped` and completed, like any final refusal.
- Test, in `EventsTest`: the test module's `WidgetListener` sends a new `HearWidgetInCellarCommand`, whose use case's permission is in `cellar`, for the names marked `inCellar`. The account doesn't have Cellar on, so the use case never runs, the delivery is `COMPLETED`, and its line is INFO, `skipped`, `product.off`, attempt 1. A second listener on `WidgetAdded` would have broken the tests that read a single delivery per event, so the existing listener does both.
- Docs: `events.md` names `product.off` among the refusals written at INFO; `patterns/logging.md` defers to it.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Without the change in `Listening`, the new test fails on the level (WARN).
- `Listening`'s set is renamed `ALREADY_HANDLED` → `QUIET_ON_FIRST_ATTEMPT`: `product.off` doesn't mean its command was already handled, so the set is named for what it decides. `events.md` gives `product.off` its own reason, the tenancy rule, rather than "the same answer forever", since turning Cellar on changes the answer.
- `patterns/logging.md`'s two lines saying a listener's first refusal is a WARN now defer to the exceptions `events.md` lists.
- Review: three points (the set's name, `events.md`'s reason, `logging.md`), all agreed and fixed in a new commit; settled.
- `dispatcher.md` and `patterns/tenancy.md` already say a listener's command is skipped quietly, so they don't change. `patterns/commands.md`'s list of refusals that mean "already handled" stays as it is: `product.off` isn't one of those.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/93
<!-- SECTION:FINAL_SUMMARY:END -->
