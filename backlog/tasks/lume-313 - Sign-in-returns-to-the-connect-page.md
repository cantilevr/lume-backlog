---
id: LUME-313
title: Sign in returns to the connect page
status: Done
assignee: []
created_date: '2026-12-18T23:01:19Z'
updated_date: '2026-12-21T02:54:00Z'
labels:
  - agents
  - console
milestone: m-4
dependencies:
  - LUME-310
  - LUME-312
type: feature
project: lume-console
ordinal: 258000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from lume-console `pages/sign-in.md` (coming back to an agent), `patterns/routing.md` (where
signing in lands).

Bumps the client to the version with "identity and notification: a sign-in link returns to the connect page".

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `/sign-in?authorization=<id>` sends the id with the link request, and keeps it in the address through every state
- [x] #2 Signing in from a link with `?authorization=<id>` lands on `/connect?authorization=<id>`; without it, on `/` as before
- [x] #3 Signed in already, `/sign-in?authorization=<id>` goes to `/connect?authorization=<id>`; an id that isn't a UUID is ignored
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `pages/sign-in.md` (Coming back to an agent) and `patterns/routing.md` (where signing in lands).

- Bump `@cantilevr/lume-api-client` to 4.22.0, the first with LUME-310: `RequestSignInLinkBody` takes an optional `authorization`.
- `/sign-in` gets a `validateSearch`: `authorization` kept only when it's a UUID (`isAuthorizationId`), otherwise dropped as if absent; `ended` kept as it is read today.
- The route's `beforeLoad`: the token's redirect to `/sign-in` keeps `?authorization=`; signed in already, it redirects to `/connect?authorization=<id>` when there is one, else to `/`.
- `SignInPage` takes the authorization id: Ask for a link and Send again send it with the email, and signing in from a link navigates to `/connect?authorization=<id>` instead of `/`.
- The address isn't touched by any of the page's states (they're component state, and changing language only invalidates the route), so the id stays in it throughout; tests check the address after each.
- One function, `landingAfterSignIn`, beside `signInHrefFor`, decides where signing in lands, for both the route's redirect and the page's navigate.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The form keeps the client's whole `RequestSignInLinkBody` as its schema (forms pattern: Orval's request schema), so `SignInLinkRequest.authorization` is `string | null | undefined` like the client's. The id is added to the request when it's sent, not held as a form value, so it can't go stale if the address changes under the page.
- With a `validateSearch`, `ended` must be validated too. It's read by its value (`search.ended !== undefined`), not by `"ended" in search`: the router validates its own output again, which has the key with `undefined`, and the alert then showed everywhere.
- The token's redirect drops `ended`; an email's link never has it.
- `pages/sign-in.md`'s "Signed in already" line now names the connect page too; the rest of the docs already described this.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/83
<!-- SECTION:FINAL_SUMMARY:END -->
