---
id: LUME-319
title: 'identity: delete ended connections'
status: To Do
assignee: []
created_date: '2026-12-18T23:01:36Z'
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
