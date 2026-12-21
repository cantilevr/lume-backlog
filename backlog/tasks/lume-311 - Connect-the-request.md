---
id: LUME-311
title: 'Connect: the request'
status: In Progress
assignee: []
created_date: '2026-12-18T23:01:13Z'
updated_date: '2026-12-21T01:22:00Z'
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
- [ ] #1 `/connect?authorization=<id>` shows the agent's name, its document's host or "Unverified", where it returns to, and the account it would work in: named in the sentence with one account where you may connect one, a `Select` of them with several, starting on the last opened
- [ ] #2 `?error=` shows "This agent's request isn't valid"; a missing or malformed id, or an unknown, expired or answered request, shows "This request has expired"; no answer or a 5xx shows "Couldn't reach lume"
- [ ] #3 With no account where you may connect an agent, it says only an owner can, with Cancel
- [ ] #4 Signed out, it goes to `/sign-in?authorization=<id>`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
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
