---
id: LUME-294
title: 'identity: connections, their domain and table'
status: Done
assignee: []
created_date: '2026-12-18T23:00:24Z'
updated_date: '2026-12-19T02:34:00Z'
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
- [x] #1 A connection belongs to its account: another account can't read it, but for the token lookup's `across_accounts` select
- [x] #2 Its changes are kept in the change history
- [x] #3 A connection ends once, with its reason; ending it again changes nothing
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From identity `domain.md` (OAuth), `persistence.md` (OAuth's tables, the repositories) and `testing.md` (OAuth and agents):

- Domain, in `identity/internal/core/domain/`: `Connection` (id, account, person, client, redirectUri, createdAt, endedAt, endReason, version), with `open(account, person, client, redirectUri, now)`, whose id is a UUIDv7 made at its opening, `end(reason, now)` and `isEnded`. `end` takes a connection that hasn't ended and fails loudly otherwise (`check`, as `Session.end`); a caller decides with `isEnded` first. `ConnectionEndReason`: `DISCONNECTED`, `REVOKED`, `REFRESH_REUSED`, `MEMBERSHIP_GONE`. `KEPT_INACTIVE` comes with Delete ended connections (LUME-319).
- Migration `V8__create_connection.sql`: `identity.connection` as `persistence.md` draws it, primary key `(account_id, id)`, a unique index on `id`, `person_id` referencing `person`, `client_id` referencing `oauth_client`, `end_reason` in its four lowercase forms, `ended_at` and `end_reason` both set or both empty, the index on `(account_id, created_at)`, and `across_accounts` (`for select using (true)`). `afterMigrate` adds `in_account` and the history trigger, as for every table with `account_id`. The jOOQ classes are regenerated.
- `ConnectionRepository` port and `JooqConnectionRepository`: `find(account, id)`, `lock(account, id)`, `findAcrossAccounts(id)`, `insert`, and `update` (version-checked, answering whether a row matched). `find` and `lock` filter by the account themselves, since `across_accounts` lets every select through the policy. `listActive` comes with LUME-320 and `deleteInactive` with LUME-319.
- Fixture: `ConnectionRows`, which inserts and updates inside a command in the connection's account, reads in an account, and reads across accounts outside any; `testing.md` lists it.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- AC #3 ("ending it again changes nothing") is read with `domain.md`: `Connection.end` fails loudly on an ended connection, and the store ends it "unless it has ended" (`disconnect-agent.md`). So the domain test checks a second `end` throws and leaves the first reason and `endedAt`; the store's no-op comes with the stores' tasks.
- Agreed with the user: a unique index on `id`. `findAcrossAccounts(id)` reads by id alone, on every agent request and token call, which the primary key `(account_id, id)` can't serve; the index serves it and holds the one row `fetchOne` expects. `persistence.md`'s row for `identity.connection` says so.
- `find` and `lock` filter by the account themselves: `across_accounts` lets every select through the policy, so a read inside account B naming account A's connection would otherwise find it. `lock`'s `for update` is also held to `in_account`'s update check.
- `update` writes only what changes after the opening: `ended_at` and `end_reason`.
- `docs/patterns/tenancy.md` now names `connection` among the tables read across accounts, and its id among the keys deliberately unique across lume.
- `ConnectionRows` writes through `platform`'s `InCommand`, so each insert and update is logged under the connection's account and the history trigger records it.

- Reviewed by a fresh reviewer, and every point was settled: the tenancy rules updated for `connection`, a history assertion that couldn't fail removed, the test's `shouldMatch` comparing every field, and the index named `connection_id_key`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/114
<!-- SECTION:FINAL_SUMMARY:END -->
