---
id: LUME-313
title: Sign in returns to the connect page
status: To Do
assignee: []
created_date: '2026-12-18T23:01:19Z'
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
