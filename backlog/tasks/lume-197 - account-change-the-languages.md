---
id: LUME-197
title: 'account: change the languages'
status: To Do
assignee: []
created_date: '2026-12-14T19:53:41Z'
labels:
  - console
milestone: m-2
dependencies: []
type: feature
project: lume-api
ordinal: 156000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Languages, Choose and remove languages.

Built from account `use-cases/change-languages.md`, `domain.md` (`changeLanguages`), `application.md` (`changeLanguages`, `LANGUAGES_CHANGE`), `persistence.md` (`update` replacing the language rows), `web.md` (`ChangeLanguagesRequest`), `README.md` (`LanguagesChanged`); platform `web/openapi.md` (the list rows).

It also makes the clients' `codeOf` read the `languages` list as the API does (decided 2026-12-09): Orval's Zod ignores `uniqueItems`, `maxItems` gives `languages.too_many`, a code the API never answers, and an unknown item at `languages[]` gives `request.field.malformed`. `codeOf` maps only Zod issues, and finds a request's schema by identity (`codeLookup`'s `bySchema`), so the uniqueness check is a refinement for `uniqueItems` on the very schema objects `api-client/src/index.ts` exports as `schemas` and passes to `codeLookup` (`clients/scripts/extras.ts` rewriting `api.zod.ts`, or `index.ts` exporting wrapped schemas), and its issue carries `params.rule: "duplicate"`, which `ruleOf` maps to `duplicate` (today an unknown issue becomes `invalid`).

The class diagram it carries:

```mermaid
classDiagram
  class AccountController {
    +PUT /accounts/[accountId]/languages
  }
  class ChangeLanguagesRequest {
    +Long version
    +List~String~ languages
  }
  class ChangeLanguages {
    <<CommandUseCase>>
    +permission LANGUAGES_CHANGE
    +execute(Command) AccountView
  }
  class ChangeLanguages_Command {
    +AccountId account
    +Long version
    +Languages languages
  }
  class AccountPermissions {
    <<enumeration>>
    LANGUAGES_CHANGE  OWNER
  }
  class AccountStore {
    +changeLanguages(@InAccount id, version, languages) Account
  }
  class Account {
    +changeLanguages(languages) Boolean
  }
  class AccountRepository {
    +update(account, now) Boolean  language rows replaced when they changed
  }
  class AccountEvents {
    <<NamedInterface events>>
  }
  class LanguagesChanged {
    <<AccountEvent>>
    +List~Language~ removed
  }
  AccountController ..> ChangeLanguagesRequest
  AccountController ..> ChangeLanguages_Command
  ChangeLanguages ..> ChangeLanguages_Command
  ChangeLanguages --> AccountStore
  ChangeLanguages --> AccountAccess
  ChangeLanguages --> LogoFiles
  ChangeLanguages ..> AccountView
  AccountStore --> AccountRepository
  AccountStore ..> Account
  AccountStore ..> EventPublisher : LanguagesChanged
  AccountEvents .. LanguagesChanged : account/events/
```

The sequence diagram is `change-languages.md`'s.

Docs: lume-api platform `web/openapi.md` (lines 64-66: the clients read `uniqueItems`, through `extras.ts`'s refinement, and a list's item codes, as the API does); account `application.md` (`changeLanguages`: no `Subject` until Cellar's Import milestone, as cellar `application.md` line 192 and `patterns/events.md` say), `use-cases/change-languages.md` ("reaches the account's streams": with Cellar's Import milestone) and `README.md` line 62 (Console through the stream: with Cellar's Import milestone).

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An owner's `PUT /accounts/{accountId}/languages` with the account's version sets its languages, order included, and answers the account; `GET /accounts/{accountId}` then answers them. A member without `account:languages:change` gets 403.
- [ ] #2 An empty list gives `languages.required`, a language twice `languages.duplicate`, one other than pt or en `language.invalid` on `languages[i]`, and another version `conflict.stale`.
- [ ] #3 A change publishes `LanguagesChanged` naming the languages removed, none when it only adds one or swaps the main one; sending the same languages changes nothing and publishes nothing.
- [ ] #4 The clients' `codeOf` gives, for the request's list, what the API gives: `languages.required` for none, `languages.duplicate` for a language twice (three of pt and en included), and `language.invalid` on an item that isn't pt or en; never `languages.too_many` or `request.field.malformed`.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
