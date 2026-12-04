---
id: LUME-62
title: 'Sign in: open the link'
status: In Progress
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-04T01:44:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-61
type: feature
project: lume-console
ordinal: 62000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-console docs/pages/sign-in.md, patterns/testing.md; designs #sign-in-signing, #sign-in-dead, #sign-in-failed

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Opening /sign-in#token=... removes the token from the address before sending it, sends it once, clears the cache and goes to /, checked by a page test until LUME-64 builds /
- [ ] #2 Signing you in (spinner after 300 ms), the link no longer works, and couldn't sign you in show as designed, in both languages, each covered by a page test
- [ ] #3 An end-to-end test signs in from the email's link
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/sign-in.md`, `patterns/testing.md`, `data.md`, `errors.md`, `accessibility.md`; designs [sign-in-signing](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#sign-in-signing), [sign-in-dead](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#sign-in-dead), [sign-in-failed](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#sign-in-failed).

- Taking the token (agreed): `app/routes/sign-in.tsx`'s `beforeLoad` reads `#token=...`; when there is one, it keeps it in a small holder in `features/identity` and redirects to `/sign-in` with `replace: true`, so the token leaves the address (`history.replaceState`) before anything is sent. While a token is held, `beforeLoad` skips the "signed in already" check, so opening a link while signed in signs in again. An empty `#token=` or any other fragment is ignored.
- `features/identity/api/use-sign-in.ts`, `useSignIn`: Orval's mutation, with the client's usual retries, answering `{ run, pending }` until `useAction` (LUME-63); once signed in it clears the cache.
- `features/identity/pages/sign-in-page.tsx` gains the Signing, Dead and Failed states:
  - The page reads the held token into its state, and an effect clears the holder and sends it, behind a ref, so it's sent once even when React runs the effect twice.
  - Signed in: the cache is cleared and you go to `/`.
  - Signing (agreed): `CardPage`'s header becomes optional; the card is empty for 300 ms, then shows the spinner and "Signing you in…" together, in a polite status region (`useDelayedPending`).
  - `identity.link.invalid`: Dead, `AskForLink` with `CircleAlert`, "This link no longer works" and its line; sending a link goes to Check your email, and "Use a different email" from there to the plain Ask.
  - No answer, a 5xx, or any other refusal (only a bug in Console can cause one, since the API refuses a malformed token as `identity.link.invalid`): Failed, with `WifiOff`, its title and line, "Try again", which sends the same token again, and the reference when there's one (`referenceOf`).
  - Focus goes to the title when Dead or Failed opens; the language links stay under the card in every state.
- `identity` locales: `signingIn`, `deadTitle`, `deadBody`, `failedTitle`, `failedBody`, `identity.link.invalid`.
- `renderRoute` draws inside `<StrictMode>`, as `main.tsx` does (agreed), so page tests run effects twice like the app.
- Tests: the page through `renderRoute`: the token gone from the address before the call and sent once, the cache cleared and `/` reached, opening a link while signed in, Signing (nothing before 300 ms, then the spinner), Dead and asking from it, Failed with and without a reference, Try again, both languages; `CardPage` without a header in `test/ui/`; the hook's test (it clears the cache).
- End to end (agreed): seed with `lume invite`, open the invite's link from Mailpit, and see `/` with `GET /api/identity/me` answering that email.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: the token is held in `features/identity` and the route redirects without it, rather than stripping it in `main.tsx` or from the page.
- Agreed: Signing has no header; the card is empty for 300 ms, then spinner and text together.
- Agreed: `renderRoute` always uses `StrictMode`.
- Agreed: the end-to-end test opens the invite's link.
<!-- SECTION:NOTES:END -->
