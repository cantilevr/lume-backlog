---
id: LUME-199
title: 'platform: a listener''s command for a product that''s off is skipped'
status: To Do
assignee: []
created_date: '2026-12-14T19:53:46Z'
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
- [ ] #1 A listener's command for a product the account has off runs nothing, and its delivery completes, written at INFO with `product.off`, never WARN.
- [ ] #2 A request's command for a product that's off is still refused with 403 `product.off`.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
