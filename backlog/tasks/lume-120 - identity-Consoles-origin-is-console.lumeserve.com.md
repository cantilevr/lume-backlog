---
id: LUME-120
title: 'identity: Console''s origin is console.lumeserve.com'
status: Done
assignee: []
created_date: '2026-12-08T15:24:56Z'
updated_date: '2026-12-09T00:17:00Z'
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
- [x] #1 The API answers a request from console.lumeserve.test, the tests' Console, with the session cookie, and refuses one from app.lumeserve.test as any other origin.
- [x] #2 A bad `lume.web.allowed-origin` fails startup with a message naming console.lumeserve.com.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
The docs (`configuration.md`, `patterns/authentication.md`, identity's `security.md`, notification's adapters and application) already name `console.lumeserve.com`; the code and tests catch up. Production's values are LUME-121's.

- `AllowedOrigin`'s startup message gives `https://console.lumeserve.com` as its example.
- The test configuration's Console becomes `https://console.lumeserve.test` (allowed origin and sign-in URL), and so do the tests that name it: `CorsTest`, `SendSignInEmailTest`, `EmailSenderChoiceTest`; `MustacheEmailTemplatesTest` and `AllowedOriginTest`'s examples use `console.lumeserve.com`.
- `CorsTest`'s "From any other origin" runs for `https://app.lumeserve.test` as well as `https://elsewhere.test`.
- `AllowedOriginTest` checks the refusal's message names `console.lumeserve.com`.
<!-- SECTION:PLAN:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/59
<!-- SECTION:FINAL_SUMMARY:END -->
