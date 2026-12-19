---
id: LUME-291
title: 'platform: the agent actor'
status: Done
assignee: []
created_date: '2026-12-18T23:00:16Z'
updated_date: '2026-12-19T00:46:00Z'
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
- [x] #1 An `AgentActor` is written into an event's header and the command log as `kind` `agent` with its person, account, connection and client, and read back the same; the log's `connection_id` holds its connection, and its log lines name it `agent:<connection id>`
- [x] #2 Each module declares the role permissions it opens to agents; `openToAgents` is their union, a permission no module lists isn't in it, and the catalogue refuses to start when one it opens isn't a role permission
- [x] #3 An agent's requests count by its account under `AGENTS`, 300 a minute (`lume.limits.agents-per-minute`), all the account's agents together
- [x] #4 An agent owns nothing: its `own` set is empty
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `platform.security`: `AgentActor(person, account, connection, client)` beside the others, named `agent` in the actor's JSON (`@JsonSubTypes`); `ConnectionId` and `OAuthClientId` as value classes beside `SessionId`.
- Command log: a migration (V7) adds `connection_id` to `platform.command` and lets `actor_kind` be `agent`; `LogEntry` carries the connection, and the person for an agent too; the jOOQ classes regenerated.
- Logging: `LogContext` writes an agent as `agent:<connection id>`.
- `DeclaredPermissions.agents` (empty unless a module overrides it); `PermissionCatalogue.openToAgents` is their union, refuses to start when one isn't in `roles`, and `own(agent)` is empty. No module opens anything yet. The gate already refuses an agent everything (no role, nothing of its own): a test pins it until LUME-305.
- Limits: `LimitRule.AGENTS` (a minute), `lume.limits.agents-per-minute` (300, at least 1), and `LimitFilter` keys an agent by its account.
- Tests: an agent through an event's header and back, the command log's row and the log line for an agent, the catalogue's agent rules, the limit filter and settings for agents.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The gate needed no change: `own(agent)` is empty and `roleOf` answers a role only for a `PersonActor`, so an agent is refused everything until LUME-305. `PermissionGateTest` pins that, with the agent of an owner in the owner's own account.
- `ConnectionId` prints as `connection:<id>` and `OAuthClientId` as `oauth-client:<id>`, as the other ids do; the log line writes the bare connection id after `agent:`, as `logging.md` says.
- In JSON, the ids are bare UUIDs (`{"kind":"agent","person":"…","account":"…","connection":"…","client":"…"}`), as a person's are.
- `LogEntry.connection` is its last parameter, defaulting to none, like `causedBy`, so the entries that tests build stay as they are.
- V7 adds `connection_id` with no check tying it to `actor_kind`; the column is written only from the actor.
- `PermissionCatalogueTest`'s `declared(...)` helper became a small `Declared` class: a sixth set went over detekt's parameter limit for functions.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/111
<!-- SECTION:FINAL_SUMMARY:END -->
