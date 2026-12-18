---
id: LUME-320
title: 'identity: list the connected agents'
status: To Do
assignee: []
created_date: '2026-12-18T23:01:39Z'
labels:
  - agents
  - console
milestone: m-4
dependencies:
  - LUME-319
type: feature
project: lume-api
ordinal: 265000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Agents, Agents in Settings.

Built from identity `use-cases/list-agents.md`, `application.md` (`ConnectionReader`, `ConnectionView`),
`web.md` (`AgentResponse`).

The class diagram it carries:

```mermaid
classDiagram
  class AgentController {
    +GET /accounts/[accountId]/identity/agents
  }
  class AgentResponse {
    +String id
    +String clientName
    +String redirectHost
    +String personId
    +String personName
    +Instant connectedAt
    +Instant lastUsedAt
  }
  class ListAgents {
    <<QueryUseCase>>
    +permission AGENTS_LIST
  }
  class ConnectionReader {
    <<ReadOnly>>
    +list(@InAccount account) List~ConnectionView~
  }
  AgentController ..> AgentResponse
  ListAgents --> ConnectionReader
```

The sequence is `list-agents.md`'s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An owner lists the account's active connections, newest first: the agent's name, where it returns to, who connected it, when, and when it was last used
- [ ] #2 Ended connections, those whose latest refresh token expired and those whose code was never exchanged aren't listed; someone without `identity:agents:list` is refused
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
