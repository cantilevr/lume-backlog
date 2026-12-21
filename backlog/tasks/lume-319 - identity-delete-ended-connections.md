---
id: LUME-319
title: 'identity: delete ended connections'
status: In Progress
assignee: []
created_date: '2026-12-18T23:01:36Z'
updated_date: '2026-12-21T12:43:00Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-318
  - LUME-317
type: feature
project: lume-api
ordinal: 264000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Agents, The connection lives on, and ends cleanly.

Built from identity `use-cases/delete-ended-connections.md`, `jobs.md` (`OAuthSweep`, per account),
`persistence.md` (`deleteInactive`), `patterns/retention.md`, `testing.md` (`SweptRows`). It erases
the connections' change rows with LUME-317's `ChangeHistory.erase`.

The class diagram it carries:

```mermaid
classDiagram
  class OAuthSweep {
    <<job>>
    +run()
  }
  class DeleteEndedConnections {
    <<CommandUseCase>>
    +permission CONNECTIONS_DELETE_ENDED
  }
  class ConnectionStore {
    +deleteInactive(@InAccount account) Int
  }
  OAuthSweep ..> DeleteEndedConnections : per account
  OAuthSweep ..> AccountDirectory : openAccounts()
  DeleteEndedConnections --> ConnectionStore
  ConnectionStore ..> ChangeHistory : erase
```

The sequence is `delete-ended-connections.md`'s.

This task closes the slice. Once the slice lands with the "land milestone" workflow, `deliver` off
(doc-6), check, in production: Claude Code still works the next day,
having refreshed; the next morning, the OAuth sweep's line is in the API's logs.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A connection is deleted, with its tokens and its change rows, 30 days after it ended, or 30 days after it stopped being active: its latest refresh token expired (60 days without a refresh), or, for one whose code was never exchanged, 30 days after it was made; the commands' own log entries stay
- [ ] #2 The sweep runs it once for each open account, in turn, after deleting the dead OAuth data
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From identity's `use-cases/delete-ended-connections.md`, `jobs.md`, `application.md`, `persistence.md`, `domain.md`, `testing.md`, `patterns/retention.md` and platform's Erasing history. Stacked on LUME-318 (#136), whose commits show here until it merges.

- **Domain**: `Connection.KEPT_INACTIVE` (30 days).
- **Repositories**: `ConnectionRepository.deleteInactive(account, now)` deletes the account's connections ended 30 days ago (`ended_at`), or not ended and whose latest refresh token (refresh, not rotated) expired 30 days ago, or not ended, holding no refresh token, and created 30 days ago; it answers their ids. `ConnectionRepository.TABLE = "identity.connection"` (agreed with the user: the core can't import jOOQ), and a repository test checks it equals `CONNECTION`'s qualified name.
- **Application**: `ConnectionStore.deleteInactive(@InAccount account)`, one transaction: `deleteInactive`, then `OAuthTokenRepository.deleteOf(ids)`, then `ChangeHistory.erase(account, ConnectionRepository.TABLE, ids)`; answers how many. `DeleteEndedConnections`, `Command(account) : Command<Int>, ForAccount`, with `identity:connections:delete-ended`, held only by the `SystemActor`.
- **Job**: `OAuthSweep` sends `DeleteDeadOAuthData` once, then `DeleteEndedConnections` for each of `AccountDirectory.openAccounts()`, in turn; its count is the sum.
- **Tests** (`@Isolated`, through `SweptRows`): `DeleteEndedConnectionsTest`: ended, expired-refresh and never-exchanged connections at and just inside the cutoff, checked against the domain's rule; their tokens gone; their change rows erased, old and new, while the command's log entry stays; another account's untouched. `OAuthSweepTest`: the job deletes dead data and each open account's ended connections, logging one `identity:connections:delete-ended` per account. `ConnectionRepositoryTest`: `TABLE` matches jOOQ.
- **Docs**: platform's Erasing history says where the name comes from; identity's layer and use-case files follow the code.
<!-- SECTION:PLAN:END -->
