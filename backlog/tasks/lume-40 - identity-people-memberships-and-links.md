---
id: LUME-40
title: 'identity: people, memberships and links'
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-02T14:42:00Z'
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
- [x] #1 IdentityApi.accountOwnedBy(email) returns the account the email owns, or none
- [x] #2 IdentityApi.inviteOwner creates the person if new and their OWNER membership if missing, cancels any live link, creates a requested invite link and publishes SignInLinkRequested, in the caller's transaction
- [x] #3 IdentityApi.issueLink issues a link with a new token, storing only its hash, issues an unused one again with a new token, and returns none for a cancelled one; IdentityApi.person returns name, email and language
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Slice 1, Invite an owner: the part of `identity` that inviting needs, reached through `IdentityApi`. Built from `docs/modules/identity/` (README, domain, application, persistence, testing) and `patterns/authentication.md`.

- **Joining:** `InAccountAspect` lets an `@OutsideAccount` method join a transaction open in an account, as `command-log.md` and identity's `application.md` already say; an `@InAccount` method still can't join another account's, or an outside one.
- **Modulith:** `platform` becomes an open module (`@ApplicationModule(type = OPEN)` on a `@PackageInfo` class), since every module uses its sub-packages; Konsist already keeps `platform.persistence.jooq` to `platform`. `identity.events` is a `@NamedInterface("events")`, so other modules reach `identity` only through `IdentityApi` and its events.
- **Domain** (`identity.internal.core.domain`): `Person.create`, `Membership.owner`, `MagicLink` (`request`, `issue`, `cancel`, `isOpen`), `Token` (32 random bytes, written as base64url without padding; `hash()` is SHA-256 of the bytes), `TokenHash`, `PersonName` (1 to 80 characters, trimmed, `PersonName(***)`), `LinkPurpose` (15 minutes to sign in, 7 days for an invite), `Role` (`OWNER`), `IdentityErrors` (the name codes). Sessions, `use`, `isLive`/`isDead` and `Role.grants` come with the tasks that use them.
- **Tables** (`V1__create_person`, `V2__create_membership`, `V3__create_magic_link`): `person` (email unique), `membership` (primary key `(account_id, id)`, unique `(account_id, person_id)`, index on `person_id`, `across_accounts` for select), `magic_link` (token hash unique, index on `person_id`). `person` and `magic_link` join the list of tables that belong to no account. Their jOOQ classes regenerated.
- **Ports and adapters:** `PersonRepository` (`find`, `findByEmail`, `insert`), `MembershipRepository` (`find`, `ownedAccountOf`, `insert`), `MagicLinkRepository` (`find`, `linksOf`, `insert`, `update` with the version check, answering whether a row matched), on jOOQ.
- **Services:** `PersonStore.inviteOwner(@InAccount account, …)`: the person by email or a new one, the `OWNER` membership if missing, every unused and uncancelled link cancelled, a requested invite link, `SignInLinkRequested` with the account. `PersonReader.get`, `accountOwnedBy`. `LinkStore.issue`: none for a cancelled, used or missing link; otherwise a new token, its hash stored, the lifetime restarted. A lost version check fails loudly.
- **Front door:** `IdentityApi` (`accountOwnedBy`, `inviteOwner` with an optional name, `person`, `issueLink`), `PersonSummary`, `IssuedLink`, the front door's copies of `PersonName` and `LinkPurpose`, and `IdentityApiImpl` mapping them. `events/SignInLinkRequested`.
- **Test fixtures:** `aPerson()`, `anOwner(account)`.
- **Tests:** domain tests for `PersonName`, `Token` and `MagicLink`; the front door through Spring and Postgres, inside a fixture command in an account where needed; the two `PersonName` copies refuse the same values.
- **Docs:** identity's README, domain, application, persistence and testing files where the code settles what they left open; `patterns/modules.md` for the open `platform`; `persistence.md` for membership's keys.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: `platform` is an open module; `issueLink` answers none for a cancelled, used or missing link; a token is written as base64url without padding; membership's primary key is `(account_id, id)`.
- **Outside calls join.** `accountOwnedBy` is `@OutsideAccount`, and `account`'s invite calls it inside its own transaction in the account, but `InAccountAspect` refused that join: it treated outside as another account. The docs said the join is allowed; agreed with the user that they're right. The aspect now lets `@OutsideAccount` (and unmarked) methods join; two new `InAccountAspectTest` cases pin both directions.
- **Reading memberships outside any account works.** `in_account` and `across_accounts` are both permissive, and Postgres never reaches `current_account()` when `across_accounts` is `true`: `accountOwnedBy` answers outside any account and inside another account's transaction alike (two tests).
- `MagicLinkId` prints `magic-link:<uuid>`: Konsist requires an id's printed kind to be its class name in kebab case.
- Moments come from the clock as they are: since LUME-85 (merged into this branch) the clock ticks in whole microseconds, as Postgres keeps them, so `IssuedLink`'s times match the row's with no truncation here.
- CI's `EventRetryTest` failures on this branch were LUME-85's bug, now fixed; it passes here alongside `IdentityApiTest` (three runs of the two together).
- `MagicLink`'s constructor mirrors its row, 10 parameters, over detekt's default `LongParameterList`. Agreed with the user in review: detekt allows constructors up to 10 parameters (`allowedConstructorParameters`, detekt 2's name for it), so entities can mirror their rows; noted in `conventions.md`.
- `IssuedLink.toString()` leaves out the token, as `Token` and `TokenHash` print `***`.
- A migration's check keeps a link's token hash, `issued_at` and `expires_at` all set or all empty.
- The events are recorded in tests by `RequestedLinks`, a test `@EventListener`: Spring's `ApplicationEvents` can't be injected through the constructor, and Modulith stores no publication while nothing listens for `SignInLinkRequested`.
- "Used" is tested by marking the row used through `LinkRows`, since `MagicLink.use` comes with signing in (LUME-52).
- **A fresh-context review** found nothing blocking; what it raised, and what was agreed with the user:
  - `inviteOwner`'s name is optional, as `account`'s invite doc has it (required for a new person, ignored for one who exists). `identity` refuses a new person with none as `Invalid`, field `person.name`, `identity.person.name.required`.
  - An invite resent while `notification` was issuing a link lost its cancel's version check and failed as a 500. `inviteOwner` now locks the person's links before cancelling (`lockLinksOf`, `for update`) and `LinkStore.issue` locks its link (`lock`). A test holds an issue open, waits until the invite is blocked on the row lock (counted in `pg_stat_activity`), then releases it; checked that it fails without the lock, with "changed while it was being cancelled".
  - A person owns at most one account: left to `account`'s lock, as agreed, and written in `domain.md`.
  - `MagicLinkId` moved to `shared`, beside `AccountId` and `PersonId`.
  - `tenancy.md` now names membership's `person_id` index as the one that doesn't start with `account_id`.
  - The rollback test now also checks the event went with the transaction: `RequestedLinks` is a `@TransactionalEventListener`, recording only what committed.
  - Test style: `toString` tests in their own `@Nested` group, a `// when` where one was missing, and a test that a closed link can't be cancelled. `InCommand.outside`, unused, removed.
  - Not changed: `TokenHash` wraps a `ByteArray`, so two equal hashes aren't `==`. Nothing compares hashes in memory yet (links are found by the database); sign-in (LUME-52) should compare by the database or `contentEquals`.
- Built only what the criteria need; the rest the docs draw (sessions, `use`, `isLive`/`isDead`, `Role.grants`, `accountsOf`, `ownersOf`, the other error codes) comes with its task.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/20
<!-- SECTION:FINAL_SUMMARY:END -->
