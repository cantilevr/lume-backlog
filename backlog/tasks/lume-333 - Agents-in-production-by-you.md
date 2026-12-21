---
id: LUME-333
title: Agents in production, by you
status: Done
assignee: []
created_date: '2026-12-18T23:02:17Z'
updated_date: '2026-12-21T20:07:52Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-323
  - LUME-327
  - LUME-332
  - LUME-334
type: chore
project: lume-infra
ordinal: 278000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 7 of Cellar: Agents, Connecting from Claude and Claude Code.

Manual checks done by you with your own Claude and Claude Code, in the production test account, once
slice 6 has landed with `deliver` off and before the final landing.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Claude, as a custom connector with `https://api.lumeserve.com/mcp`, connects through its metadata document and adds random wines to the test account
- [x] #2 Claude Code connects through a loopback redirect and does the same
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->
