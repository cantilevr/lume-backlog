---
id: LUME-294
title: 'identity: connections, their domain and table'
status: To Do
assignee: []
created_date: '2026-12-18T23:00:24Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-293
type: feature
project: lume-api
ordinal: 239000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from identity `domain.md` (`Connection`, `ConnectionEndReason`), `persistence.md`
(`identity.connection` with its `across_accounts` select and the history trigger on it, in its own
migration after the authorizations'). Of `ConnectionRepository` it builds `find`, `lock`,
`findAcrossAccounts`, `insert` and `update`; `listActive` comes with list agents (LUME-320) and
`deleteInactive` with Delete ended connections (LUME-319).

The class diagram it carries:

```mermaid
classDiagram
  class Connection {
    +ConnectionId id
    +AccountId account
    +PersonId person
    +OAuthClientId client
    +RedirectUri redirectUri
    +ConnectionEndReason? endReason
    +open(account, person, client, redirectUri, now)$ Connection
    +end(reason, now)
  }
  class ConnectionEndReason {
    <<enum>>
    DISCONNECTED
    REVOKED
    REFRESH_REUSED
    MEMBERSHIP_GONE
  }
  class ConnectionRepository {
    <<interface>>
    +find(account, id) Connection?
    +lock(account, id) Connection?
    +findAcrossAccounts(id) Connection?
    +insert(connection)
    +update(connection) Boolean
  }
  Connection --> ConnectionEndReason
  ConnectionRepository ..> Connection
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A connection belongs to its account: another account can't read it, but for the token lookup's `across_accounts` select
- [ ] #2 Its changes are kept in the change history
- [ ] #3 A connection ends once, with its reason; ending it again changes nothing
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
