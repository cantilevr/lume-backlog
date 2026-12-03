---
id: LUME-54
title: 'identity: me and my language'
status: In Progress
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-03T17:12:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-53
type: feature
project: lume-api
ordinal: 54000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-api docs/modules/identity/use-cases/get-me.md, change-my-language.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 GET /identity/me returns the signed-in person; without a session, 401
- [ ] #2 PATCH /identity/me changes their language, and their next email is in it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/modules/identity/use-cases/get-me.md` and `change-my-language.md`. This is the first `PATCH`, so it also builds `platform`'s `Change<T>`.

**platform**
- `Change<T>`, sealed: `Keep`, `Set(value)`, `Clear`, with `or(current)`. Jackson, configured once: a missing field is `Keep`, `null` is `Clear`.
- `Fields.change(name, change, build)`: `Keep` stays `Keep`; `Set(v)` becomes `Set(build(v))`; `Clear` runs `build(null)`, so a value type that can't be empty refuses it (`language.required`).
- The spec: a `Change<T>` field is optional and refers to its value schema. It is nullable only when the type argument is (`Change<String?>`), so the generated clients don't accept `null` for a field that can't be cleared.
- The JSON converter also accepts `application/merge-patch+json`. The spec keeps `application/json`.

**identity**
- `Person.changeLanguage(language): Boolean`.
- `PersonRepository.lock(id)` (`FOR UPDATE`) and `update(person): Boolean`, which matches the version and raises it.
- `PersonStore.changeLanguage(person, Change<Language>)`: locks the person, resolves the change, updates only if it changed, and `check`s the update. It is outside any account.
- `PersonReader.get(person)`, already there, serves `GetMe`.
- `GetMe` (query, `ME_VIEW`) and `ChangeMyLanguage` (command, `ME_CHANGE_LANGUAGE`, not claimed), both answering `MeView`.
- `IdentityController`: `GET /identity/me` and `PATCH /identity/me` (`ChangeMeRequest`), answering `MeResponse`. Without a `PersonActor`, it answers 401 `auth.required`.

**Tests**
- Web tests: `GET` with and without a session; `PATCH` to `en` followed by a sign-in link request, whose email is in English; `{}`, `null`, `"fr"`, an unknown field, and `application/merge-patch+json`.
- Unit tests: `Change`, `Fields.change`, and `Person.changeLanguage`.
- Use-case tests: `ChangeMyLanguage` (no-op writes nothing, version raised) and `GetMe`.
- A test that two concurrent changes both answer 200.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- A command that carries a version uses optimistic locking only (409 `conflict.stale`). A command that states a fact locks the row it reads and writes, so concurrent calls wait for each other and the last one wins. The version check stays in every update as a safety net. Agreed with the user.
- A `Change` field is nullable in the spec only when it can be cleared, because Orval turns a nullable field into `T | null` and `zod.null()`. Agreed with the user.
<!-- SECTION:NOTES:END -->
