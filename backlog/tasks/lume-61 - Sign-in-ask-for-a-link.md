---
id: LUME-61
title: 'Sign in: ask for a link'
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-04T01:39:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-60
type: feature
project: lume-console
ordinal: 61000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-console docs/pages/sign-in.md; designs #sign-in, #sign-in-unknown, #sign-in-invalid, #sign-in-ended, #sign-in-check, #sign-in-check-ready, #link-request-failed

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Ask, unknown email, invalid email, session ended (/sign-in?ended), check your email, check after the minute, too soon and couldn't send show as designed, in both languages
- [x] #2 "Send again" counts down from 60 seconds or Retry-After; "Use a different email" goes back with the address kept
- [x] #3 Signed in already, /sign-in sends you to /, checked by a page test until LUME-64 builds /
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/sign-in.md`, `patterns/forms.md`, `errors.md`, `language.md`, `accessibility.md`, `features.md`; designs [sign-in](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#sign-in), [sign-in-unknown](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#sign-in-unknown), [sign-in-invalid](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#sign-in-invalid), [sign-in-ended](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#sign-in-ended), [sign-in-check](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#sign-in-check), [sign-in-check-ready](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#sign-in-check-ready), [link-request-failed](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#link-request-failed).

- `ui/card-page.tsx`, `CardPage`, from shadcn's `login-01`: a card centred on a plain page, an optional icon beside the title (an `h1`), the line under it, the content, and small print below the card.
- `ui/` gains a small control for the language links ("Português · English"): the current one as text, the other as a link-styled button; it takes its words from props.
- `features/identity/api/use-request-sign-in-link.ts`: Orval's mutation with the client's `retry: false`, answering `{ run, pending }`, the shape `useLumeForm` takes; it moves onto `useAction` with LUME-63.
- `features/identity/pages/sign-in-page.tsx`: the Ask and Check states, held in the page.
  - Ask: `useLumeForm` with `RequestSignInLinkBody`, `TextField` for the email, "Email me a link", `FormAlert` with "Couldn't send the link. Try again.", and the session-ended alert only at `/sign-in?ended`.
  - Sent, or `identity.link.too_soon` (caught by the page before the form sees it): Check your email, with the address, "Send again" counting down from 60 seconds or `params.retryAfter`, and "Use a different email", which goes back with the address still in the field.
  - Send again: sends to the same address; sent restarts the 60 seconds, `too_soon` restarts from `retryAfter`; any other failure shows an alert in the Check card (agreed: a new state).
  - Focus goes to Check's title when it opens, and to the email field after "Use a different email"; the countdown is announced once, politely.
- `app/routes/sign-in.tsx`, a thin route (agreed): `beforeLoad` reads `GET /identity/me`; when it answers, you're sent to `/`; a 401, no answer or a 5xx draws the page. `head` sets "Sign in · lume", and `__root` draws `HeadContent`.
- The language links change i18next's language and keep it in `lume.language` (`changeLanguage`); the names sit in `platform`'s namespace by code, since they aren't translated.
- `identity` locales: the page doc's text for these states.
- Tests: the page through `renderRoute`, in both languages: each state, the countdown (fake timers), Send again, Use a different email keeping the address, the failures, `axe` in the main state, and signed in sending you to `/`; `CardPage` and the language control in `test/ui/`; the hook's test.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: routes stay thin files in `app/routes/` (TanStack's plugin reads only there) that draw a feature's page; features have `pages/`, not `routes/`. `features.md` changes to match.
- Agreed: `useRequestSignInLink` is a plain `{ run, pending }` until `useAction` exists (LUME-63).
- Agreed: Send again failing shows an alert in the Check card, a state the design and the page doc don't have yet.
- Agreed: the tab's title is set here for `/sign-in`; focus moving to the heading on navigation isn't drafted yet.
- `useRequestSignInLink`'s `run` answers the seconds before another link can be asked: 60 once sent, or `params.retryAfter` on `identity.link.too_soon`. So `too_soon` reaches Check your email as a success, and the form never sees it.
- The language links reload the route after changing the language, so the route's `head` re-reads the tab's title in the new language. That costs one `GET /identity/me` in `beforeLoad`.
- Sending again keeps no form, so the Check card shows its failure through `platform/errors`' `failureOf`, which moved there from `useLumeForm` so both share it. It takes the fields its caller shows (`fields: ["email"]`): a refusal on them that a person can cause reads its own sentence (`identity.email.unknown`, if the person was removed meanwhile), and one only a bug in Console can cause still reads the bug sentence with the reference.
- The client stays behind `api/` and `platform/`, as lint requires: `isSignedIn` sits in `api/use-me.ts`, the request's schema and type are re-exported from the hook's file, and `platform/api` gains `isApiFailure`.
- The countdown holds when it ends and the time it last read; each tick reads the clock again and sets a timeout to the next whole second. Every tick is a new state, so a timer firing early, or a clock rounded by the browser, schedules another tick and never stalls the countdown. Sending again restarts it in place, so "Send again" keeps focus.
- The announcement is a polite live region mounted with the page, so it exists before anything is said. Each countdown is a new round: the region empties, and 100 ms later says "Send again in N seconds", the same sentence included. Its text is fixed when the countdown starts, so changing language doesn't say it again.
- The session-ended alert goes once you've asked for a link, even though `?ended` stays in the address.
- `too_soon` without `params.retryAfter` counts down from 60.
- After review (a fresh-context reviewer): the countdown no longer stalls on an early timer; Send again keeps focus; the live region outlives each round; a Console-bug refusal on the email reads the bug sentence.
- `AskForLink`, `CheckEmail` and `LanguageLinks` are tested through the page, since the page doc names the page as the owner of every one of their states; `CardPage`, `ChoiceLinks` and `Announcement` have their own tests in `test/ui/`.
- The page test advances fake time one second at a time, since each tick of the countdown is set from the one before.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/8
<!-- SECTION:FINAL_SUMMARY:END -->
