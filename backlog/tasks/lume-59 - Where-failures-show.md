---
id: LUME-59
title: Where failures show
status: In Progress
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-03T21:48:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-58
type: feature
project: lume-console
ordinal: 59000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-console docs/patterns/errors.md, forms.md; designs #page-not-found, #unreachable

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A refusal tied to a field shows under it; one that isn't, and an action with no answer or a 5xx, show in FormAlert, with the reference when the API gave one
- [ ] #2 An address that isn't a page shows #page-not-found; no answer when Console opens shows #unreachable
- [ ] #3 Each code's text comes through textFor, as patterns/errors.md says
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/patterns/errors.md` and `forms.md`; designs [page-not-found](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#page-not-found), [unreachable](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#unreachable), and the alert in [details-failed](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#details-failed) / [link-request-failed](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#link-request-failed).

- Add `react-hook-form` and `@hookform/resolvers`.
- `platform/i18n`: `textFor` stays; add `hasSentence(code)` and `isConsoleBug(code)`, so the reference and Sentry can tell a code with no sentence and a Console-bug code apart.
- `platform/errors/`:
  - `referenceOf(error)`: the trace id, only for a failure that isn't a refusal (a 5xx, or a code with no sentence); none with no answer.
  - `Reference`: the first 8 characters, small, with a copy button that copies all of it ("Copy reference", then "Copied").
  - `FormAlert`: shadcn's `Alert`, destructive, with a sentence and the `Reference` under it.
  - `ErrorPage`: shadcn's `Empty` with an icon, title, body, an action and an optional reference, for every page error (later ones reuse it).
  - `NotFoundPage` (#page-not-found: "Go to lume", to `/`) and `UnreachablePage` (#unreachable: "Try again", which reloads the route).
  - `sentry.ts`: `reportToSentry(error)` sends `client.api.unexpected` and the Console-bug codes, with the trace id as a tag when there's one; never a refusal, never no answer, and never a 5xx, which the API reports itself. Called from the query client's query and mutation `onError`.
- `platform/forms/` (failures only, as agreed: Save/Discard/Saved, stale and leaving come with LUME-72):
  - `useLumeForm({ schema, defaults, action })`: react-hook-form with the Zod resolver, `mode: 'onTouched'`, text trimmed before it's checked and sent, each failed check's message is `textFor({ code: codeOf(issue), params })`. On submit it runs the action; a `LumeApiError` is shown where it belongs: each `fields` refusal under its field, a refusal not tied to a field in the form's alert with its sentence, no answer or a 5xx in the alert as "Couldn't save. Check your connection and try again." (a form may name its own, as sign-in's "Couldn't send the link"), with the reference when there's one. The alert goes as you type, or on the next submit. Focus moves to the first field with an error.
  - The action is any `{ run, pending }` shape, so it works before `useAction` (LUME-63) and takes it unchanged.
  - `LumeForm`, `TextField` (shadcn's `Field`, `Input`, `FieldError`, `FieldDescription`), and `FormAlert` placed above the buttons.
- Routes: `__root`'s `notFoundComponent` draws `NotFoundPage`; `_signedIn`'s `errorComponent` draws `UnreachablePage` when `GET /identity/me` has no answer or a 5xx (your accounts join it in LUME-64).
- `platform` locales: the errors.md Text keys (`reference`, `copyReference`, `copied`, `tryAgain`, `notFoundTitle`, `notFoundBody`, `goToLume`, `unreachableTitle`, `checkConnection`) and forms.md's "Couldn't save".
- Tests: `platform/forms` with a one- or two-field form written in the test (refused before sending, refused by the API on a field, a field-less refusal, no answer, a 5xx with its reference, a code with no sentence with its reference); `Reference`, `FormAlert`, `ErrorPage`, `referenceOf`, `reportToSentry` file by file; the root's not-found and `_signedIn`'s unreachable through `renderRoute`, with `axe` on each page.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: LUME-59 builds `platform/forms` only as far as failures need; Save/Discard/Saved, `conflict.stale` and leaving come with LUME-72.
- Agreed: Console sends `client.api.unexpected` and the Console-bug codes to Sentry, but leaves 5xx to the API, which reports them in its own project (a change to errors.md).
- Agreed: a form's action is any `{ run, pending }` shape; "Couldn't save" is the default a form may replace; Try again on #unreachable reloads the route; `ErrorPage` and `Reference` live in `platform/errors/`.
<!-- SECTION:NOTES:END -->
