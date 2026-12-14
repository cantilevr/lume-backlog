---
id: LUME-200
title: 'cellar: unpublish the wines a removed language leaves unnamed'
status: Done
assignee: []
created_date: '2026-12-14T19:53:49Z'
updated_date: '2026-12-14T21:39:00Z'
labels:
  - cellar
milestone: m-2
dependencies:
  - LUME-199
type: feature
project: lume-api
ordinal: 159000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Languages, Choose and remove languages.

Built from cellar `use-cases/unpublish-unnamed.md` (its sequence diagram), `application.md` (`unpublishUnnamed`), `README.md` (the listener `cellar:unpublish-unnamed`, `cellar:wines:unpublish-unnamed` held by the `SystemActor`). It is `cellar`'s first listener on another module's event; it follows `notification`'s `SignInLinkListener`.

The class diagram it carries:

```mermaid
classDiagram
  class UnpublishUnnamedListener {
    <<Component, adapter/event>>
    +NAME = "cellar:unpublish-unnamed"
    +on(LanguagesChanged)  sends only when removed isn't empty
  }
  class UnpublishUnnamed {
    <<CommandUseCase>>
    +permission WINES_UNPUBLISH_UNNAMED
    +execute(Command) Int
  }
  class UnpublishUnnamed_Command {
    <<ForAccount>>
    +AccountId account
    +List~Language~ removed
  }
  class CellarPermissions {
    <<enumeration>>
    WINES_UNPUBLISH_UNNAMED  system only
  }
  class WineStore {
    +unpublishUnnamed(@InAccount account, removed) Int
  }
  UnpublishUnnamedListener ..> LanguagesChanged : account's events named interface
  UnpublishUnnamedListener --> Dispatcher
  UnpublishUnnamedListener ..> UnpublishUnnamed_Command
  UnpublishUnnamed ..> UnpublishUnnamed_Command
  UnpublishUnnamed --> WineStore
  WineStore ..> ListingApi : nameOnlyIn
  WineStore --> WineRepository : lock, update
  WineStore ..> EventPublisher : WineUnpublished
```

Docs: lume-api cellar `application.md` (the listener's class; lines 429-431, the public views' "one exception" becomes two: a wine left so while Cellar was off, and one whose publish or change raced the removal); `use-cases/unpublish-unnamed.md` (the race, accepted, beside the Cellar-off note).

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Removing English takes back to drafts the published wines named only in English, each with a `WineUnpublished`; drafts, and wines also named in Portuguese, stay as they were.
- [x] #2 Adding a language or swapping the main one unpublishes nothing, and `LanguagesChanged` delivered twice unpublishes once.
- [x] #3 An account with Cellar off: its wines stay as they were, and the delivery completes.
- [x] #4 After English is added back, such a wine's `missing` no longer lists `name`, and it stays a draft.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from cellar `use-cases/unpublish-unnamed.md`, `application.md` (`unpublishUnnamed`) and `README.md`, following `notification`'s `SignInLinkListener`.

- `CellarPermissions.WINES_UNPUBLISH_UNNAMED` (`cellar:wines:unpublish-unnamed`), in `system` only.
- `UnpublishUnnamed` (`CommandUseCase<Command, Int>`), its `Command(account, removed: List<Language>) : ForAccount`, calling `WineStore.unpublishUnnamed`.
- `WineStore.unpublishUnnamed(@InAccount account, removed): Int`, one writing transaction: `ListingApi.nameOnlyIn(account, Languages.of(removed))`, then for each wine: `lock`, `wine.unpublish()`, and only when it was published, `update` and `WineUnpublished`. Answers how many.
- `UnpublishUnnamedListener` in `cellar/internal/adapter/event/`, `@Listener("cellar:unpublish-unnamed")` on `account`'s `LanguagesChanged`, sending the command only when `removed` isn't empty. The command id from the event and listener, and the skip when Cellar is off, are `Listening`'s (LUME-199).
- Tests:
  - `UnpublishUnnamedTest`: the command sent as the `SystemActor` unpublishes the published wines named only in the removed language, logged under its name, answering how many, with a `WineUnpublished` each; drafts and wines also named in Portuguese stay as they were.
  - `UnpublishUnnamedListenerTest`: through `ChangeLanguages`, removing English sends those wines back to drafts; adding a language or swapping the main one leaves them published once the delivery completes; delivering the same `LanguagesChanged` again doesn't run the command again.
- Docs: the use case file gets its class diagram and the race beside the Cellar-off note; `application.md` gets the listener's class, and its public views' "one exception" becomes two.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `@Listener` is `@Async`, so a test calling the listener directly returns before the delivery runs. The "delivered twice" test waits for the second delivery's own log line from `Listening`, then checks the wine, so the class is `@Isolated` with captured output. Checked by mutation: with `Listening.commandIdFor` made random, that test fails.
- To show that a second delivery doesn't run again, the test puts the unpublished wine back to published between the two deliveries. A second run would unpublish it again; the claim keeps it published.
- A listing `nameOnlyIn` answers that has no wine fails loudly (`checkNotNull`) rather than being skipped: during the Cellar release only `cellar` creates listings (listing's README, "One listing, one product, for now"), so it would be a bug, as `getAll` treats an id with no listing.
- The `Permission` enum in `openapi.json` gains `cellar:wines:unpublish-unnamed`.
- Review: the flow's loop now locks each wine and writes only the published ones, as the code does; `testing.md` names the new use of `WineBuilder.update()`.
- Agreed with the user: the race the other way round is accepted, not fixed. `nameOnlyIn` reads names before any wine is locked, so a change that names a wine in a kept language, committing while this command waits on its lock, is unpublished anyway; the seller publishes it again. Documented in the use case file.
- Docs: the use case file gains its class diagram and both accepted races; `application.md` gains the listener's class, and its public views now name two exceptions.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/94
<!-- SECTION:FINAL_SUMMARY:END -->
