---
id: LUME-311
title: 'Connect: the request'
status: Done
assignee: []
created_date: '2026-12-18T23:01:13Z'
updated_date: '2026-12-21T02:08:00Z'
labels:
  - agents
  - console
milestone: m-4
dependencies:
  - LUME-302
type: feature
project: lume-console
ordinal: 256000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from lume-console `pages/connect.md`, `patterns/routing.md` (`/connect`, outside `_signedIn`),
`patterns/features.md`. Designs: `#connect`, `#connect-several`, `#connect-unverified`,
`#connect-invalid`, `#connect-gone`, `#connect-no-account`, `#connect-loading`.

Bumps the client to the version with "identity: allow an authorization", which brings
`identity:agents:connect` into the spec's permissions, as the accounts offered need.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `/connect?authorization=<id>` shows the agent's name, its document's host or "Unverified", where it returns to, and the account it would work in: named in the sentence with one account where you may connect one, a `Select` of them with several, starting on the last opened
- [x] #2 `?error=` shows "This agent's request isn't valid"; a missing or malformed id, or an unknown, expired or answered request, shows "This request has expired"; no answer or a 5xx shows "Couldn't reach lume"
- [x] #3 With no account where you may connect an agent, it says only an owner can, with Cancel
- [x] #4 Signed out, it goes to `/sign-in?authorization=<id>`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `pages/connect.md`, `patterns/routing.md`, `patterns/features.md` and the designs `#connect`, `#connect-several`, `#connect-unverified`, `#connect-invalid`, `#connect-gone`, `#connect-no-account`, `#connect-loading`.

- Bump `@cantilevr/lume-api-client` to 4.20.0, the version with "identity: allow an authorization", for `getAuthorization` and `identity:agents:connect` (`permissionOf.allowAuthorization`).
- `identity`: `model/authorization.ts` (`Authorization`, `ClientKind`) and `api/use-authorization.ts` (`authorizationQuery`, `loadAuthorization`, `useAuthorization`, mapping the API's answer); exported from `index.ts` with `LanguageLinks`, which the page shows under its card.
- `account`: `api/use-connectable-accounts.ts`: your accounts holding `identity:agents:connect` (through `platform/access`' `isHeld`, since only `platform/access` reads `.permissions`), and the one to start on (`lume.lastAccount` when it's among them, else the first). `pages/connect-page.tsx` draws Ask, with the account named in the sentence or a `Select`, Invalid, Gone and No account; Allow and Cancel are drawn, and LUME-312 wires them.
- `app/routes/connect.tsx`, outside `_signedIn`: validates `authorization` and `error`; `?error=` draws Invalid and a missing or non-UUID `authorization` draws Gone, calling nothing; else loads you as `_signedIn` does (language, Sentry's user), a 401 going to `/sign-in?authorization=<id>`; then loads the authorization and your accounts. `not_found`, `expired` and `answered` draw Gone; no answer or a 5xx draws "Couldn't reach lume". Its title, "Connect an agent · lume"; the card, then a spinner, while it loads.
- `ui/CardPage`: a header with media (the agent's icon in a box beside its name and line), and fine print made optional, since the connect page has no terms line; `features.md` follows.
- Tests: the route's page test for each state, the hooks' tests, `CardPage`'s; `test/builders/people.ts`' owner holds `identity:agents:connect`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Client 4.20.0 is the API's version with "identity: allow an authorization" (the client's version is the API's). It also brings five refusal codes with no sentence yet; agreed with the user: `identity.authorization.*` read "This request has expired. Start again from your agent." (in `identity`, `connect.md`), `request.too_many` "Too many requests. Wait a moment and try again." (`errors.md`), `cellar.seller.not_found` "This seller doesn't exist." (in `cellar`, noted in `errors.md`, since Console never calls it).
- lume-api's spec types `/identity/authorizations/{id}`'s id as a string on purpose (it answers a malformed one as `not_found`), so `isAuthorizationId` checks it with `z.uuid()`, and a malformed id shows Gone without a call. DRAFT-1 types it as a UUID, as every other path id is.
- The languages under the card: signed in, the route sets your language on every load, so the sign-in page's `LanguageLinks` (which `router.invalidate()`s) would switch straight back. Agreed with the user: on Ask and No account they send Change my language, as your menu does (`identity`'s new `YourLanguageLinks`); on Invalid, Gone and Loading, which load no one, they're the browser's choice, as on Sign in. `connect.md` and `language.md` say so.
- `_signedIn`'s loading of you (Sentry's user, the language) moved to `identity`'s `loadYou`, which both routes call; each maps a 401 to its own `/sign-in`.
- Loading: the router's pending state already waits 300 ms, so the card shows then with its spinner in it, rather than an empty card first and the spinner 300 ms later as the design has it; `connect.md`'s Loading row says so.
- `ui/`: `CardPage` takes `footer`, `media` (an icon in a 40px box beside the title and line, muted with `isMediaMuted`), `isPending` (a spinner in a 256px card), and its content and fine print are optional, since Connect has no terms line. `Consent` is new: the question and its lines. `features.md` follows.
- Allow and Cancel are drawn in `CardPage`'s new `footer` (the design's `CardFooter`), on Ask and No account, with nothing behind them yet: LUME-312 wires them.
- Gone once the API has refused the request is drawn signed in, so its languages send Change my language too (`ConnectGone isSignedIn`); Gone from the address alone keeps the browser's choice.
- `identity`'s `loadYouOrSignIn(queryClient, signInHref)` loads you for both `_signedIn` and `/connect`.

- Any other refusal while the page loads (a 429 `request.too_many`, say) shows `platform`'s `PageFailed`, "This page couldn't load", filling the screen as "Couldn't reach lume" does, since there's no shell around it: `PageFailed` takes `fillsScreen`. Agreed with the user, who also chose to leave the messages' icons as `CardPage` draws them (16px, the title's colour) rather than the design's 20px, muted. `connect.md` and `errors.md` say so.
- Drafts from this task: DRAFT-1, authorization ids are UUIDs in the spec (lume-api); DRAFT-2, Console's tab title follows a change of language.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/81
<!-- SECTION:FINAL_SUMMARY:END -->
