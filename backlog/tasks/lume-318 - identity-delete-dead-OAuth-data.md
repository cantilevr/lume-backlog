---
id: LUME-318
title: 'identity: delete dead OAuth data'
status: In Progress
assignee: []
created_date: '2026-12-18T23:01:33Z'
updated_date: '2026-12-21T12:16:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From identity's `use-cases/delete-dead-oauth-data.md`, `jobs.md`, `persistence.md`, `domain.md`, `testing.md` and `patterns/retention.md`:

- **Domain**:
  - `Authorization.deadSince`: the earliest of `deniedAt`, `usedAt` and the approval's `codeExpiresAt`, or `expiresAt` when never answered; `Authorization.KEPT_DEAD` (1 day).
  - `OAuthToken.KEPT_EXPIRED` (1 day); `OAuthClient.KEPT_UNUSED` (90 days).
- **Repositories** (bulk deletes, answering how many rows went):
  - `AuthorizationRepository.deleteDead(now)`: `coalesce(least(used_at, denied_at, code_expires_at), expires_at)` a day old, which is exactly `deadSince`. It also filters on `least(used_at, denied_at, code_expires_at, expires_at)`, the existing index's expression, which is never later than `deadSince`, so the index serves without changing what is deleted.
  - `OAuthTokenRepository.deleteExpired(now)`: access tokens, and rotated refresh tokens, expired a day ago (served by `oauth_token (kind, expires_at)`). A refresh token not yet rotated is never taken.
  - `OAuthTokenRepository.deleteOrphaned()`: tokens whose `connection_id` names no connection, reading `connection` through `across_accounts`.
  - `OAuthClientRepository.deleteUnused(now)`: clients last used 90 days ago that no connection names.
- **Application**: `AuthorizationStore.deleteDead()`, `@Transactional @OutsideAccount`, running the four in one transaction and answering the sum; `DeleteDeadOAuthData` (`CommandUseCase<Command, Int>`, `data object Command`), with `IdentityPermissions.OAUTH_DATA_DELETE_DEAD` (`identity:oauth-data:delete-dead`), held only by the `SystemActor`.
- **Job**: `OAuthSweep` in `adapter/job`, `@Scheduled(cron = "${lume.oauth.sweep-cron:0 0 5 * * *}", zone = "UTC")`, `@SchedulerLock(name = "sweep-oauth")`, `run(): Int?` sending the command once. LUME-319 adds the per-account step. The test config sets `lume.oauth.sweep-cron: "-"`.
- **Tests**: `OAuthSweepTest`, `@Isolated`, through `SweptRows` (which gains inserts for authorizations, tokens, connections and clients, what's left of each, and a purge of an account's connections): authorizations at and just inside the cutoff for each way of dying, agreeing with `deadSince`; access and rotated refresh tokens around the cutoff, and a connection's latest refresh token long expired surviving; clients unused 90 days with and without a connection naming them; no token left without its connection, a purged account's included. `AuthorizationTest` for `deadSince`.
- **Docs**: identity's `jobs.md` (`run() Int?`), `delete-dead-oauth-data.md` ("all four deletes"), `testing.md` (`SweptRows`), and `platform`'s jobs table gains the OAuth sweep.
<!-- SECTION:PLAN:END -->
