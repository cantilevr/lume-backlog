---
id: LUME-318
title: 'identity: delete dead OAuth data'
status: To Do
assignee: []
created_date: '2026-12-18T23:01:33Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-316
type: feature
project: lume-api
ordinal: 263000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Agents, The connection lives on, and ends cleanly.

Built from identity `use-cases/delete-dead-oauth-data.md`, `jobs.md` (`OAuthSweep`,
`lume.oauth.sweep-cron`, lock `sweep-oauth`), `persistence.md` (`deleteDead`, `deleteExpired`,
`deleteOrphaned`, `deleteUnused`), `patterns/retention.md`, `testing.md` (`SweptRows`). It comes
first, so it builds `OAuthSweep` and its schedule, sending this command once a day; Delete ended
connections (LUME-319) adds the per-account step.

The class diagram it carries:

```mermaid
classDiagram
  class OAuthSweep {
    <<job>>
    +run()
  }
  class DeleteDeadOAuthData {
    <<CommandUseCase>>
    +permission OAUTH_DATA_DELETE_DEAD
    +execute(Command) Int
  }
  class AuthorizationStore {
    +deleteDead() Int @OutsideAccount
  }
  OAuthSweep ..> DeleteDeadOAuthData : once
  DeleteDeadOAuthData --> AuthorizationStore
```

The sequence is `delete-dead-oauth-data.md`'s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Daily at 05:00 UTC, authorizations are deleted a day after dying: used, denied, expired unanswered, or approved and never redeemed
- [ ] #2 An access token is deleted a day after its hour, and a rotated refresh token a day after its own expiry; a connection's latest refresh token is left
- [ ] #3 A client is deleted once no connection names it and it went 90 days unused
- [ ] #4 No token is left without its connection, a purged account's included
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
