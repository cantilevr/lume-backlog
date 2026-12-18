---
id: LUME-328
title: 'cellar: the agent adds and changes a wine'
status: To Do
assignee: []
created_date: '2026-12-18T23:02:02Z'
labels:
  - agents
  - cellar
milestone: m-4
dependencies:
  - LUME-324
  - LUME-326
type: feature
project: lume-api
ordinal: 273000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6 of Cellar: Agents, The agent keeps the catalogue.

Built from cellar `mcp.md` (`cellar_add_wine`, `cellar_change_wine`, `ChangeWineInput`, safe to
repeat, the descriptions), `patterns/agents.md` (Repeating a call). The sequence is platform `mcp.md`'s,
A call.

The class diagram it carries:

```mermaid
classDiagram
  class CellarTools {
    +cellar_add_wine
    +cellar_change_wine
  }
  class ChangeWineInput {
    +UUID wineId
    +ChangeWineRequest wine
  }
  class CellarPermissions {
    WINES_ADD  open to agents
    WINES_CHANGE  open to agents
  }
  CellarTools ..> AddWineRequest
  CellarTools ..> ChangeWineInput
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An agent adds a wine as a draft and changes one with the version it read, answering what the endpoints answer, refusals as tool errors with the same codes
- [ ] #2 A change with a stale version is refused `conflict.stale`; adding a wine the account has is refused `cellar.wine.duplicate`, naming it
- [ ] #3 `cellar_change_wine` is marked idempotent and `cellar_add_wine` isn't
- [ ] #4 The change is recorded as the person, through the agent's connection
- [ ] #5 Each tool's description says what a repeat means: a stale version, read the wine again; a duplicate, the wine is already there; and that photos and technical sheets stay in Console
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
