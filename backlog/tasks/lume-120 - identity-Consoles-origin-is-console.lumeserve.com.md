---
id: LUME-120
title: 'identity: Console''s origin is console.lumeserve.com'
status: To Do
assignee: []
created_date: '2026-12-08T15:24:56Z'
updated_date: '2026-12-08T15:26:57Z'
labels:
  - console
milestone: m-1
dependencies:
  - LUME-119
type: chore
project: lume-api
ordinal: 95000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Catalogue, Console at console.lumeserve.com.

Built from lume-api `configuration.md`. Production's values are set in LUME-121, and the code has no default of its own, so this task changes the test configuration, the tests and `AllowedOrigin`'s message.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The API answers a request from console.lumeserve.test, the tests' Console, with the session cookie, and refuses one from app.lumeserve.test as any other origin.
- [ ] #2 A bad `lume.web.allowed-origin` fails startup with a message naming console.lumeserve.com.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
