---
id: LUME-318
title: 'identity: delete dead OAuth data'
status: Done
assignee: []
created_date: '2026-12-18T23:01:33Z'
updated_date: '2026-12-21T12:54:00Z'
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
- [x] #1 Daily at 05:00 UTC, authorizations are deleted a day after dying: used, denied, expired unanswered, or approved and never redeemed
- [x] #2 An access token is deleted a day after its hour, and a rotated refresh token a day after its own expiry; a connection's latest refresh token is left
- [x] #3 A client is deleted once no connection names it and it went 90 days unused
- [x] #4 No token is left without its connection, a purged account's included
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From identity's `use-cases/delete-dead-oauth-data.md`, `jobs.md`, `persistence.md`, `domain.md`, `testing.md` and `patterns/retention.md`:

- **Domain**: `Authorization.deadSince` (the earliest of `deniedAt`, `usedAt` and the approval's `codeExpiresAt`, or `expiresAt` when never answered) and `Authorization.KEPT_DEAD` (1 day); `OAuthToken.KEPT_EXPIRED` (1 day); `OAuthClient.KEPT_UNUSED` (90 days).
- **Repositories**, bulk deletes answering how many rows went:
  - `AuthorizationRepository.deleteDead(now)`: `coalesce(least(used_at, denied_at, code_expires_at), expires_at)` a day old, exactly `deadSince`. It also filters on the existing index's `least` of all four, never later than `deadSince`, so the index serves without changing what goes.
  - `OAuthTokenRepository.deleteExpired(now)`: access tokens and rotated refresh tokens expired a day ago; a refresh token not yet rotated is never taken.
  - `OAuthTokenRepository.deleteOrphaned()`: tokens whose connection is gone, reading `connection` through `across_accounts`.
  - `OAuthClientRepository.deleteUnused(now)`: clients last used 90 days ago that no connection, nor any authorization still kept, names.
- **Application**: `AuthorizationStore.deleteDead()`, one transaction outside any account, answering the sum; `DeleteDeadOAuthData` with `identity:oauth-data:delete-dead`, held only by the `SystemActor`.
- **Job**: `OAuthSweep`, daily at 05:00 UTC (`lume.oauth.sweep-cron`), lock `sweep-oauth`, sending the command once. LUME-319 adds the per-account step.
- **Tests**: `DeleteDeadOAuthDataTest` and `OAuthSweepTest`, `@Isolated`, through `SweptRows`; `AuthorizationTest` for `deadSince`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- A job holds its lock a minute (`defaultLockAtLeastFor`), so a second run in the same minute is skipped. That's why each existing sweep test runs its job once. `OAuthSweepTest` runs the job once; `DeleteDeadOAuthDataTest` sends the command as the `SystemActor`, as the job does, once per case. identity's `testing.md` says so.
- The `oauth_authorization_dead` index is on `least` of all four timestamps, which for an answered authorization can be earlier than `deadSince` (an approval in its last minute outlives `expires_at`). The delete applies the exact rule and uses the index's expression only to narrow; a test case at that edge fails without the exact rule.
- Agreed with the user, from review: an authorization still kept keeps its client. Before, a registered client unused 90 days could be swept between an authorization's start and its Allow, and Allow failed with a 500 (`checkNotNull` in `clientOf`). persistence.md, domain.md, retention.md, the use case doc and platform's jobs table say so.
- **A known gap remains**: the sweep's snapshot can miss an authorization whose insert hasn't committed yet, so in a window of milliseconds around 05:00 the client can still go and Allow still fails with a 500. Closing it would mean Allow refusing with `identity.oauth_client.unknown` when the client is gone, or start locking the client row while it inserts. Left for the user to decide.
- Agreed with the user, from review: `deleteExpired` and `deleteOf` lock their tokens in id order before deleting (`deleteLocked`, the links' shape), so the sweep can't deadlock with ending a connection. persistence.md says so.
- From review: `retention.md` now lists approved-and-never-redeemed authorizations, and that a client goes only once nothing names it; identity's jobs table rendered as two tables and is one again.
- The new System permission regenerates `openapi.json` and `mcp-tools.json` (the `Permission` enum); `MetricsTest`'s daily jobs include `sweep-oauth`; platform's jobs table gains the OAuth sweep.
- Review: three rounds with a fresh-context reviewer; every point settled.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/136
<!-- SECTION:FINAL_SUMMARY:END -->
