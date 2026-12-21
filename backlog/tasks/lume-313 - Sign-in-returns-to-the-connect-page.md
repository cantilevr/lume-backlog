---
id: LUME-313
title: Sign in returns to the connect page
status: In Progress
assignee: []
created_date: '2026-12-18T23:01:19Z'
updated_date: '2026-12-21T02:45:00Z'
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
- [ ] #1 `/sign-in?authorization=<id>` sends the id with the link request, and keeps it in the address through every state
- [ ] #2 Signing in from a link with `?authorization=<id>` lands on `/connect?authorization=<id>`; without it, on `/` as before
- [ ] #3 Signed in already, `/sign-in?authorization=<id>` goes to `/connect?authorization=<id>`; an id that isn't a UUID is ignored
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `pages/sign-in.md` (Coming back to an agent) and `patterns/routing.md` (where signing in lands).

- Bump `@cantilevr/lume-api-client` to 4.22.0, the first with LUME-310: `RequestSignInLinkBody` takes an optional `authorization`.
- `/sign-in` gets a `validateSearch`: `authorization` kept only when it's a UUID (`isAuthorizationId`), otherwise dropped as if absent; `ended` kept as it is read today.
- The route's `beforeLoad`: the token's redirect to `/sign-in` keeps `?authorization=`; signed in already, it redirects to `/connect?authorization=<id>` when there is one, else to `/`.
- `SignInPage` takes the authorization id: Ask for a link and Send again send it with the email (`useRequestSignInLink`'s request gains an optional `authorization`), and signing in from a link navigates to `/connect?authorization=<id>` instead of `/`.
- The address isn't touched by any of the page's states (they're component state, and changing language only invalidates the route), so the id stays in it throughout; tests check the address after each.
- Tests in `test/features/identity/pages/sign-in-page.test.tsx`, one per criterion and state change.
- Docs: `pages/sign-in.md` and `patterns/routing.md` already describe this; updated only where the code ends up saying more.
<!-- SECTION:PLAN:END -->
