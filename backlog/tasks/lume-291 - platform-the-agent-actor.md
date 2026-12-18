---
id: LUME-291
title: 'platform: the agent actor'
status: To Do
assignee: []
created_date: '2026-12-18T23:00:16Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-285
type: feature
project: lume-api
ordinal: 236000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from `modules/platform/security/actors.md` (`AgentActor`, `ConnectionId`, `OAuthClientId`, the
actor's JSON, `PermissionCatalogue.agents` and `openToAgents`), `modules/platform/persistence/persistence.md`
(the command log's `connection_id`), `modules/platform/limits/limits.md` (`AGENTS`),
`patterns/permissions.md` (Agents), `modules/platform/observability/logging.md`. No agent can connect
yet: this is what the slice builds on. Until the gate learns agents (LUME-305), it refuses an agent
everything.

The class diagram it carries:

```mermaid
classDiagram
  class Actor {
    <<sealed interface>>
  }
  class AgentActor {
    +PersonId person
    +AccountId account
    +ConnectionId connection
    +OAuthClientId client
  }
  class ConnectionId {
    <<value class>>
    +UUID value
  }
  class OAuthClientId {
    <<value class>>
    +UUID value
  }
  class PermissionCatalogue {
    +Set~Permission~ agents
    +Set~Permission~ openToAgents
  }
  class LimitRule {
    <<enum>>
    AGENTS
  }
  Actor <|.. AgentActor
  AgentActor --> ConnectionId
  AgentActor --> OAuthClientId
  LimitFilter ..> LimitRule : an agent by its account
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An `AgentActor` is written into an event's header and the command log as `kind` `agent` with its person, account, connection and client, and read back the same; the log's `connection_id` holds its connection, and its log lines name it `agent:<connection id>`
- [ ] #2 Each module declares the role permissions it opens to agents; `openToAgents` is their union, a permission no module lists isn't in it, and the catalogue refuses to start when one it opens isn't a role permission
- [ ] #3 An agent's requests count by its account under `AGENTS`, 300 a minute (`lume.limits.agents-per-minute`), all the account's agents together
- [ ] #4 An agent owns nothing: its `own` set is empty
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
