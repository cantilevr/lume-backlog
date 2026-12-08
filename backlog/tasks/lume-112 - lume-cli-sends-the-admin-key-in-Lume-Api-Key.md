---
id: LUME-112
title: lume-cli sends the admin key in Lume-Api-Key
status: Done
assignee: []
created_date: '2026-12-08T15:12:43Z'
updated_date: '2026-12-08T16:45:00Z'
labels:
  - cli
dependencies:
  - LUME-111
type: chore
project: lume-cli
ordinal: 91000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
lume-api now takes the admin key in Lume-Api-Key instead of X-Api-Key. lume-cli sets the header itself in its API client, so it sends the new name, and its doc on calling the API says so.

Built from: lume-cli src/api/client.ts; docs/patterns/calling-the-api.md; doc-10
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Every lume command sends the key in Lume-Api-Key and no longer in X-Api-Key
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `src/api/client.ts` configures the admin client with the key in `Lume-Api-Key` instead of `X-Api-Key`; every command gets its client from there, so this one change covers them all.
- Each command's test (`invite`, `products on`/`off`, `accounts list`) asserts the request carries the key in `Lume-Api-Key` and has no `X-Api-Key`.
- `docs/patterns/calling-the-api.md` names the new header.

This merges together with LUME-111 (lume-api takes the key in `Lume-Api-Key`): each alone breaks admin calls.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Nothing in lume-cli runs against a real lume-api (testing.md): the command tests fake the API with MSW, so they pass without LUME-111. No lume-backlog document names the header; only tasks do.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cli/pull/7
<!-- SECTION:FINAL_SUMMARY:END -->
