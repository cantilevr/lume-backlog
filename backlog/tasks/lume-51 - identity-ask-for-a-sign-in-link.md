---
id: LUME-51
title: 'identity: ask for a sign-in link'
status: In Review
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-03T13:45:00Z'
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
- [ ] #1 POST /identity/sign-in-links answers 202 for a known email and sends the email; an unknown email answers identity.email.unknown
- [ ] #2 A second request within the minute answers identity.link.too_soon with Retry-After
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `IdentityPermissions` (in `application/permission/`) with all seven permissions `application.md` lists, held as the README says, like `AccountPermissions`; `SIGN_IN_LINKS_REQUEST` is the anonymous actor's.
- `IdentityErrors.EMAIL_UNKNOWN` and `LINK_TOO_SOON`.
- `RequestSignInLink` command use case, outside any account, calling `PersonStore.requestSignInLink(email)` (`@OutsideAccount`): lock `SIGN_IN_EMAIL` on the email, find the person (or refuse `Invalid`, field `email`: `identity.email.unknown`), lock their links, refuse `TryLater` `identity.link.too_soon` with the seconds left when the latest `SIGN_IN` link was created under a minute ago, cancel every open link (invite links included), request a `SIGN_IN` link, publish `SignInLinkRequested` with no account.
- `IdentityController` with `POST /identity/sign-in-links` and `RequestSignInLinkRequest`, answering 202; the spec regenerated.
- The spec marks an operation the anonymous actor may call as needing no credentials: `security: [{}, {session: [perm]}]`.
- Tests: use case tests for a known email (event published, email sent), an open invite link cancelled, unknown email, too soon, the seconds left and after the minute (`TestClock`, `@Isolated`); web tests for 202, an invalid email's 422 and the 429 with `Retry-After`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: asking for a sign-in link cancels every open link of the person, not only the live one, so a link that was requested but never issued, or that expired, can't be issued later beside the new one. An open invite link is cancelled too. Only `SIGN_IN` links count toward the one-a-minute limit.
- Not handled, as agreed: a person whose links were all swept has no rows to lock, so an invite and a sign-in request at the same moment could both leave an open link.
- `IdentityPermissions` declares every permission up front, as `AccountPermissions` does, with a test that they're held as the README says.
- The first anonymous endpoint showed that the spec marked every operation as needing the session cookie. Agreed: `PermissionsInSpec` adds an empty requirement before the scheme's when `PermissionCatalogue` gives the permission to the `AnonymousActor`. It has no scope, so `extras.ts` still finds exactly one permission. The clients' test read the permission from `security[0]`; it now reads it across every requirement, as `extras.ts` does. The committed-spec test pins the shape.
- Asked for in review: detekt's `TooManyFunctions` goes from 11 to 20 per class, file and object, so a step can stay its own small helper. `LongMethod` and `CyclomaticComplexMethod` stay at their defaults.
- `RequestedLinks` gained `latestFor(person)` for the tests.
<!-- SECTION:NOTES:END -->
