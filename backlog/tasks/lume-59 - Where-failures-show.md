---
id: LUME-59
title: Where failures show
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-04T00:52:00Z'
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
- [x] #1 A refusal tied to a field shows under it; one that isn't, and an action with no answer or a 5xx, show in FormAlert, with the reference when the API gave one
- [x] #2 An address that isn't a page shows #page-not-found; no answer when Console opens shows #unreachable
- [x] #3 Each code's text comes through textFor, as patterns/errors.md says
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/patterns/errors.md` and `forms.md`; designs [page-not-found](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#page-not-found), [unreachable](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#unreachable), and the alert in [details-failed](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#details-failed) / [link-request-failed](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#link-request-failed).

- Add `react-hook-form` and `@hookform/resolvers`.
- `platform/i18n`: `textFor` stays; add `hasSentence(code)` and `isConsoleBug(code)`, so the reference and Sentry can tell a code with no sentence and a Console-bug code apart.
- `platform/errors/`:
  - `referenceOf(error)`: the trace id, only for a failure that isn't a refusal (a 5xx, or a code with no sentence); none with no answer.
  - `Reference`: `ui/`'s `CopyableId` with the platform's words: the first 8 characters, small, with a copy button that copies all of it ("Copy reference", then "Copied").
  - `FormAlert`: shadcn's `Alert`, destructive, with a sentence and the `Reference` under it.
  - Page errors are built on `ui/`'s `PageMessage` (shadcn's `Empty` with an icon, title, description, action and footer; a `main` filling the screen for a page of its own), which the later page errors reuse.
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
- `ui/` gains `Form`, `FailureAlert`, `CopyableId` and `PageMessage`, so `platform/` writes no classes; `features.md`'s table lists them.
- `isUnreachable(error)`, in `platform/api/failures.ts`: no answer or a 5xx; the forms and `_signedIn` share it. `_signedIn`'s error component rethrows anything else, for the route's error boundary (LUME-65).
- The Zod resolver is given an error map, so each failed check's message is `textFor({ code: codeOf(issue, schema), params })`, with `max`/`min` from the issue; values are trimmed before the resolver, so the trimmed values are what's checked and sent.
- `refuse` takes optional `{ params, errors, traceId }` (the trace id as `Lume-Trace-Id`), and `noAnswer(method, path)` answers with a network error; `testing.md` says so.
- Added `react-hook-form`, `@hookform/resolvers`, `@testing-library/user-event` and `axe-core`; `accessibilityViolations()` in `platform/testing/` runs `axe` (contrast off, since jsdom lays nothing out).
- Sentry is checked by starting it in the test with `beforeSend` catching the events: Vitest can't spy on the SDK's ESM exports.
- A `type="email"` input drops leading and trailing spaces itself, so the trimming test uses a text field.
- Agreed, after review: a refusal only a bug in Console can cause, at the top or on one of its fields, or a refusal for a field the form doesn't have, shows in `FormAlert` as the Console-bug sentence with the reference, and goes to Sentry (`causedByConsole`). Form errors a person can cause never go to Sentry.
- Agreed: the reference also shows for `client.api.unexpected` and the Console-bug codes, whose sentences ask for it; `errors.md` says so.
- `_signedIn`'s error page shows "Couldn't reach lume" only when its own loader failed; a page under it that fails is left to its own error page (LUME-65). Nothing under it loads data yet, so no test reaches that branch.
- `CopyableId` restarts its 2 seconds on each click and clears its timer when it goes. `PageMessage`'s title is an `h1` when it fills the screen, and an `h2` within the shell.
- Not done here: the tab's title ("Page not found · lume") and focus moving to the heading after navigation (`accessibility.md`); no route sets `head` yet. Agreed: it goes to LUME-65 as an acceptance criterion; that's a change in `lume-backlog`, made outside this task.
- Agreed: a form's action is any `{ run, pending }` shape; "Couldn't save" is the default a form may replace; Try again on #unreachable reloads the route; `ErrorPage` and `Reference` live in `platform/errors/`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/6
<!-- SECTION:FINAL_SUMMARY:END -->
