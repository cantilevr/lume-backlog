---
id: LUME-312
title: 'Connect: Allow and Cancel'
status: To Do
assignee: []
created_date: '2026-12-18T23:01:16Z'
labels:
  - agents
  - console
milestone: m-4
dependencies:
  - LUME-311
type: feature
project: lume-console
ordinal: 257000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from lume-console `pages/connect.md` (Allow, Cancel, Couldn't answer), `patterns/forms.md`.
Designs: `#connect-allowing`, `#connect-failed`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Allow sends the account picked and takes the browser to the answer's `redirectTo`; Cancel, on the request or on "Only an account's owner can connect an agent", denies and does the same
- [ ] #2 While one is sent both buttons are disabled; a request not found, expired or answered shows "This request has expired"; no answer, a 5xx or another refusal shows "Couldn't send your answer. Try again." above the buttons
- [ ] #3 An end-to-end test allows a pending authorization and lands on the agent's redirect URI with a code
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
