---
id: LUME-40
title: 'identity: people, memberships and links'
status: In Progress
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-02T13:37:02Z'
labels: []
milestone: m-0
dependencies:
  - LUME-84
  - LUME-85
type: feature
project: lume-api
ordinal: 40000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: lume-api docs/modules/identity/README.md, domain.md, application.md, persistence.md; patterns/authentication.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 IdentityApi.accountOwnedBy(email) returns the account the email owns, or none
- [ ] #2 IdentityApi.inviteOwner creates the person if new and their OWNER membership if missing, cancels any live link, creates a requested invite link and publishes SignInLinkRequested, in the caller's transaction
- [ ] #3 IdentityApi.issueLink issues a link with a new token, storing only its hash, issues an unused one again with a new token, and returns none for a cancelled one; IdentityApi.person returns name, email and language
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Slice 1, Invite an owner: the part of `identity` that inviting needs, reached through `IdentityApi`. Built from `docs/modules/identity/` (README, domain, application, persistence, testing) and `patterns/authentication.md`.

- **Modulith:** `platform` becomes an open module (`@ApplicationModule(type = OPEN)` on a `@PackageInfo` class), since every module uses its sub-packages; Konsist already keeps `platform.persistence.jooq` to `platform`. `identity.events` is a `@NamedInterface("events")`, so other modules reach `identity` only through `IdentityApi` and its events.
- **Domain** (`identity.internal.core.domain`): `Person.create`, `Membership.owner`, `MagicLink` (`request`, `issue`, `cancel`, `canIssue`), `Token` (32 random bytes, written as base64url without padding; `hash()` is SHA-256 of the bytes), `TokenHash`, `PersonName` (1 to 80 characters, trimmed, `PersonName(***)`), `LinkPurpose` (15 minutes to sign in, 7 days for an invite), `Role` (`OWNER`), `IdentityErrors` (the name codes). Sessions, `use`, `isLive`/`isDead` and `Role.grants` come with the tasks that use them.
- **Tables** (`V1__create_person`, `V2__create_membership`, `V3__create_magic_link`): `person` (email unique), `membership` (primary key `(account_id, id)`, unique `(account_id, person_id)`, index on `person_id`, `across_accounts` for select), `magic_link` (token hash unique, index on `person_id`). `person` and `magic_link` join the list of tables that belong to no account. Their jOOQ classes regenerated.
- **Ports and adapters:** `PersonRepository` (`find`, `findByEmail`, `insert`), `MembershipRepository` (`find`, `ownedAccountOf`, `insert`), `MagicLinkRepository` (`find`, `linksOf`, `insert`, `update` with the version check, answering whether a row matched), on jOOQ.
- **Services:** `PersonStore.inviteOwner(@InAccount account, …)`: the person by email or a new one, the `OWNER` membership if missing, every unused and uncancelled link cancelled, a requested invite link, `SignInLinkRequested` with the account. `PersonReader.get`, `accountOwnedBy`. `LinkStore.issue`: none for a cancelled, used or missing link; otherwise a new token, its hash stored, the lifetime restarted. A lost version check fails loudly.
- **Front door:** `IdentityApi` (`accountOwnedBy`, `inviteOwner`, `person`, `issueLink`), `PersonSummary`, `IssuedLink`, the front door's copies of `PersonName` and `LinkPurpose`, and `IdentityApiImpl` mapping them. `events/SignInLinkRequested`.
- **Test fixtures:** `aPerson()`, `anOwner(account)`.
- **Tests:** domain tests for `PersonName`, `Token` and `MagicLink`; the front door through Spring and Postgres, inside a fixture command in an account where needed; the two `PersonName` copies refuse the same values.
- **Docs:** identity's README, domain, application, persistence and testing files where the code settles what they left open; `patterns/modules.md` for the open `platform`; `persistence.md` for membership's keys.
<!-- SECTION:PLAN:END -->
