---
id: LUME-200
title: 'cellar: unpublish the wines a removed language leaves unnamed'
status: To Do
assignee: []
created_date: '2026-12-14T19:53:49Z'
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
- [ ] #1 Removing English takes back to drafts the published wines named only in English, each with a `WineUnpublished`; drafts, and wines also named in Portuguese, stay as they were.
- [ ] #2 Adding a language or swapping the main one unpublishes nothing, and `LanguagesChanged` delivered twice unpublishes once.
- [ ] #3 An account with Cellar off: its wines stay as they were, and the delivery completes.
- [ ] #4 After English is added back, such a wine's `missing` no longer lists `name`, and it stays a draft.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
