---
id: LUME-294
title: 'identity: connections, their domain and table'
status: In Progress
assignee: []
created_date: '2026-12-18T23:00:24Z'
updated_date: '2026-12-19T02:10:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From identity `domain.md` (OAuth), `persistence.md` (OAuth's tables, the repositories) and `testing.md` (OAuth and agents):

- Domain, in `identity/internal/core/domain/`: `Connection` (id, account, person, client, redirectUri, createdAt, endedAt, endReason, version), with `open(account, person, client, redirectUri, now)`, whose id is a UUIDv7 made at its opening, `end(reason, now)` and `isEnded`. `end` takes a connection that hasn't ended and fails loudly otherwise (`check`, as `Session.end`); a caller decides with `isEnded` first. `ConnectionEndReason`: `DISCONNECTED`, `REVOKED`, `REFRESH_REUSED`, `MEMBERSHIP_GONE`. `KEPT_INACTIVE` comes with Delete ended connections (LUME-319).
- Migration `V8__create_connection.sql`: `identity.connection` as `persistence.md` draws it, primary key `(account_id, id)`, `person_id` referencing `person`, `client_id` referencing `oauth_client`, `end_reason` in its four lowercase forms, `ended_at` and `end_reason` both set or both empty, the index on `(account_id, created_at)`, and `across_accounts` (`for select using (true)`). `afterMigrate` adds `in_account` and the history trigger, as for every table with `account_id`. The jOOQ classes are regenerated.
- `ConnectionRepository` port and `JooqConnectionRepository`: `find(account, id)`, `lock(account, id)`, `findAcrossAccounts(id)`, `insert`, and `update` (version-checked, answering whether a row matched). `find` and `lock` filter by the account themselves, since `across_accounts` lets every select through the policy. `listActive` comes with LUME-320 and `deleteInactive` with LUME-319.
- Fixture: `ConnectionRows`, which inserts and updates inside a command in the connection's account, reads in an account, and reads across accounts outside any; `testing.md` lists it.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- AC #3 ("ending it again changes nothing") is read with `domain.md`: `Connection.end` fails loudly on an ended connection, and the store ends it "unless it has ended" (`disconnect-agent.md`). So the domain test checks a second `end` throws and leaves the first reason and `endedAt`; the store's no-op comes with the stores' tasks.
<!-- SECTION:NOTES:END -->
