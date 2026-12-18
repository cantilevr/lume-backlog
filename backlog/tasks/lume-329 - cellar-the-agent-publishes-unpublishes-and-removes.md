---
id: LUME-329
title: 'cellar: the agent publishes, unpublishes and removes'
status: To Do
assignee: []
created_date: '2026-12-18T23:02:05Z'
labels:
  - agents
  - cellar
milestone: m-4
dependencies:
  - LUME-328
type: feature
project: lume-api
ordinal: 274000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6 of Cellar: Agents, The agent keeps the catalogue.

Built from cellar `mcp.md` (`cellar_publish_wine`, `cellar_unpublish_wine`, `cellar_remove_wine`,
`WineVersionInput`, the hints, the descriptions). The sequence is platform `mcp.md`'s, A call.

The class diagram it carries:

```mermaid
classDiagram
  class CellarTools {
    +cellar_publish_wine
    +cellar_unpublish_wine
    +cellar_remove_wine
  }
  class WineVersionInput {
    +UUID wineId
    +Long version
  }
  class CellarPermissions {
    WINES_PUBLISH  open to agents
    WINES_UNPUBLISH  open to agents
    WINES_REMOVE  open to agents
  }
  CellarTools ..> WineVersionInput
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An agent publishes, unpublishes and removes a wine with the version it read, refused as the endpoints refuse
- [ ] #2 Publishing and unpublishing are marked idempotent; removing is marked destructive and idempotent
- [ ] #3 Photos, technical sheets and import aren't open to agents
- [ ] #4 Each tool's description says what a repeat means: a stale version, read the wine again; and that photos and technical sheets stay in Console
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
