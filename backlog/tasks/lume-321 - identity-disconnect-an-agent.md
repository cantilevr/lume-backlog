---
id: LUME-321
title: 'identity: disconnect an agent'
status: To Do
assignee: []
created_date: '2026-12-18T23:01:42Z'
labels:
  - agents
  - console
milestone: m-4
dependencies:
  - LUME-320
type: feature
project: lume-api
ordinal: 266000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Agents, Agents in Settings.

Built from identity `use-cases/disconnect-agent.md`. It ends the connection with LUME-303's
`ConnectionStore.end`.

The class diagram it carries:

```mermaid
classDiagram
  class AgentController {
    +DELETE /accounts/[accountId]/identity/agents/[connectionId]
  }
  class DisconnectAgent {
    <<CommandUseCase>>
    +permission AGENTS_DISCONNECT
  }
  class DisconnectAgent_Command {
    +AccountId account
    +ConnectionId connection
  }
  DisconnectAgent ..> DisconnectAgent_Command
  DisconnectAgent --> ConnectionStore : end, DISCONNECTED
```

The sequence is `disconnect-agent.md`'s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An owner disconnects any of the account's agents: 204, its tokens deleted, its next call and refresh refused
- [ ] #2 Disconnecting one already ended answers 204 and changes nothing; an unknown one is 404 `identity.agent.not_found`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
