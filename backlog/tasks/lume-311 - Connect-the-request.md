---
id: LUME-311
title: 'Connect: the request'
status: To Do
assignee: []
created_date: '2026-12-18T23:01:13Z'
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
