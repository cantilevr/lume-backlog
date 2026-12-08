---
id: LUME-112
title: lume-cli sends the admin key in Lume-Api-Key
status: To Do
assignee: []
created_date: '2026-12-08T15:12:43Z'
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
- [ ] #1 Every lume command sends the key in Lume-Api-Key and no longer in X-Api-Key
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
