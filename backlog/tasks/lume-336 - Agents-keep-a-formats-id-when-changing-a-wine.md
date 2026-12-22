---
id: LUME-336
title: Agents keep a format's id when changing a wine
status: To Do
assignee: []
created_date: '2026-12-22T19:16:25Z'
labels:
  - cellar
  - agents
milestone: m-5
dependencies: []
type: feature
project: lume-api
ordinal: 280000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A format an agent sends without its id is a new one, so every buyer's cart drops the old one. `cellar_change_wine`'s description already says an offer without an id is new; it doesn't say what that costs.

Built from cellar `mcp.md` (each description tells the agent…). The description itself is in `ChangeWineTool.kt`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `cellar_change_wine`'s description says that a format sent without its id is a new one, so buyers' carts drop the old: the agent sends back each format it keeps with its id
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
