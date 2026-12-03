---
id: LUME-51
title: 'identity: ask for a sign-in link'
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-03T14:25:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-50
type: feature
project: lume-api
ordinal: 51000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-api docs/modules/identity/use-cases/request-sign-in-link.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 POST /identity/sign-in-links answers 202 for a known email and sends the email; an unknown email answers identity.email.unknown
- [x] #2 A second request within the minute answers identity.link.too_soon with Retry-After
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `IdentityPermissions` (in `application/permission/`) with all seven permissions `application.md` lists, held as the README says, like `AccountPermissions`; `SIGN_IN_LINKS_REQUEST` is the anonymous actor's.
- `IdentityErrors.EMAIL_UNKNOWN` and `LINK_TOO_SOON`.
- `RequestSignInLink` command use case, outside any account, calling `PersonStore.requestSignInLink(email)` (`@OutsideAccount`): lock the person's row (or refuse `Invalid`, field `email`: `identity.email.unknown`), lock their links, read the clock, refuse `TryLater` `identity.link.too_soon` with the seconds left when the latest `SIGN_IN` link was created under a minute ago, cancel every open link (invite links included), request a `SIGN_IN` link, publish `SignInLinkRequested` with no account.
- `IdentityController` with `POST /identity/sign-in-links` and `RequestSignInLinkRequest`, answering 202; the spec regenerated.
- `inviteOwner` locks an existing person's row before their links, and reads the clock after both, so it and a sign-in request wait for each other.
- The spec marks an operation the anonymous actor may call as needing no credentials: `security: [{}, {session: [perm]}]`.
- Tests: use case tests for a known email (event published, email sent), an open invite link cancelled, unknown email, too soon, the seconds left and after the minute (`TestClock`, `@Isolated`); web tests for 202, an invalid email's 422 and the 429 with `Retry-After`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: asking for a sign-in link cancels every open link of the person, not only the live one, so a link that was requested but never issued, or that expired, can't be issued later beside the new one. An open invite link is cancelled too. Only `SIGN_IN` links count toward the one-a-minute limit.
- Review found the invite/sign-in race was wider than the zero-links case we'd accepted. Under READ COMMITTED, a waiting `select ... for update` on the links never sees a link the other transaction inserted. Agreed: both paths lock the person row first (`PersonRepository.lockByEmail`). That also closes the zero-links case. `IdentityApiTest` "waits for a sign-in link being asked for, then cancels it" covers it; it fails with `inviteOwner` back on `findByEmail`.
- Both paths read the clock once their locks are held, so a request that waited isn't told `Retry-After: 61` and doesn't get a back-dated `createdAt`.
- `Retry-After` and `params.retryAfter` round up from nanoseconds through one helper, `TryLater.wholeSeconds`, which `Problems` uses too. Before, under a millisecond left gave 0.
- Agreed: the `SIGN_IN_EMAIL` advisory lock is gone, along with its `LockSpace` entry (we're pre-production, so it isn't kept as retired). The person row already queues two requests for one email, and an unknown email writes nothing. `TransactionLocksTest` lost its other-space check, since `INVITE_EMAIL` is now the only space.
- `IdentityPermissions` declares every permission up front, as `AccountPermissions` does, with a test that they're held as the README says.
- The first anonymous endpoint showed that the spec marked every operation as needing the session cookie. Agreed: `PermissionsInSpec` adds an empty requirement before the scheme's when `PermissionCatalogue` gives the permission to the `AnonymousActor`. It has no scope, so `extras.ts` still finds exactly one permission. The clients' test read the permission from `security[0]`; it now reads it across every requirement, as `extras.ts` does. `PermissionsInSpecTest` checks an anonymous operation gets `{}` and a role's doesn't, and the committed spec pins it.
- Asked for in review: detekt's `TooManyFunctions` goes from 11 to 20 per class, file and object, so a step can stay its own small helper. `LongMethod` and `CyclomaticComplexMethod` stay at their defaults.
- `RequestedLinks` gained `latestFor(person)` for the tests.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/33
<!-- SECTION:FINAL_SUMMARY:END -->
