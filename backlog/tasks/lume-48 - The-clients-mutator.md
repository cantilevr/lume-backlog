---
id: LUME-48
title: The clients' mutator
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-47
type: chore
project: lume-api
ordinal: 48000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: lume-api docs/modules/platform/web/openapi.md "The clients"
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every request is sent with `credentials: 'include'`, and every request that changes something sends an Idempotency-Key, a UUIDv7, reused on its retries
- [ ] #2 No answer, 503 and 409 account.invite.in_progress are retried; 429 and 409 command.in_progress wait for Retry-After; at most 3 retries, 4 attempts in all, waiting 1, 2 then 4 seconds; 30 seconds per request; `retry: false` turns it off
- [ ] #3 A refusal throws LumeApiError with status, code, params, fields and traceId; no answer throws it with code client.api.unreachable and the cause
- [ ] #4 codeOf turns a Zod failure into its lume code, and isRefusal(error, code) accepts only known codes
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
