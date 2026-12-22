---
id: LUME-336
title: Agents keep a format's id when changing a wine
status: In Review
assignee: []
created_date: '2026-12-22T19:16:25Z'
updated_date: '2026-12-22T19:58:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
`cellar_change_wine`'s description says an offer without an `id` is new, but not what that costs. Reword that sentence in `ChangeWineTool.kt` to match cellar `mcp.md` ("Each description tells the agent…"): an offer kept is sent back with its `id`, since one without is a new one and buyers' carts drop the old. The tool's JSON names formats "offers" (Glossary: Cellar calls a wine's offers formats), so the description says "offer". `ChangeWineToolTest` pins the description; update its expected text.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `docs/modules/cellar/mcp.md` already states this; no API doc changes.
- Built on `lume-335/seller-wines-by-id`; once it merged, `cellar/cart` was merged in and the pull request retargeted there.
<!-- SECTION:NOTES:END -->
