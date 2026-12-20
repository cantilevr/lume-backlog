---
id: LUME-305
title: 'identity: what an agent may do'
status: In Progress
assignee: []
created_date: '2026-12-18T23:00:56Z'
updated_date: '2026-12-20T12:37:00Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-302
type: feature
project: lume-api
ordinal: 250000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from identity `application.md` (the gate's `allows` and `granted` for an `AgentActor`),
`modules/platform/security/actors.md` (Permissions and the gates), `patterns/permissions.md` (Agents).
After LUME-302, which brings `identity:agents:connect`.

The class diagram it carries:

```mermaid
classDiagram
  class PermissionGate {
    +allows(actor, account, permission) Boolean
    +granted(actor, account) Set~Permission~
  }
  class PermissionCatalogue {
    +Set~Permission~ openToAgents
  }
  PermissionGate ..> AgentActor
  PermissionGate ..> PermissionCatalogue : open to agents
  PermissionGate ..> MembershipRepository : the person's role
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An agent is allowed a permission only in its own account, only when it's open to agents, and only while its person's role there grants both it and `identity:agents:connect`
- [ ] #2 `granted` answers, for an agent, its person's role grants limited to those open to agents, and nothing in another account or once the role no longer grants `identity:agents:connect`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from identity's `application.md` (the gate's `allows` and `granted` for an `AgentActor`), `platform/security/actors.md` (Permissions and the gates) and `patterns/permissions.md` (Agents). `PermissionCatalogue.openToAgents` and its start-up check already exist.

- **Gate.** In `IdentityApiImpl`: for an `AgentActor`, the role is read with `roleIn` only when the account is the agent's own, and only kept while it grants `identity:agents:connect`; the permissions it may grant are `openToAgents` rather than `roles`. `allows` and `granted` share this, so they can't disagree. `roleOf` becomes a `when` over the sealed `Actor`.
- **Fixtures.** `DeclaredTestPermissions` opens two of its three role permissions to agents (`WIDGETS_ADD`, `WINES_ADD`), leaving `WIDGETS_READ` closed.
- **Tests.** `PermissionGateTest.Agents`, replacing the test that an agent is refused everything.
- **Docs.** `application.md` (`granted` is empty for an actor that isn't a person or an agent) and `testing.md` (`DeclaredTestPermissions` opens two to agents).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `OWNER` is the only role and grants everything, so the role can stop granting `identity:agents:connect` only by the membership going. The tests for "no longer grants `identity:agents:connect`" remove the membership; a role without it arrives with team members.
<!-- SECTION:NOTES:END -->
