---
id: LUME-52
title: 'identity: sign in and sign out'
status: In Progress
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-03T14:40:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-51
type: feature
project: lume-api
ordinal: 52000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-api docs/configuration.md; modules/identity/use-cases/sign-in.md, sign-out.md, web.md, security.md; patterns/authentication.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 POST /identity/sessions with a live link's token marks it used and sets the `lume_session` cookie on `lume.web.cookie-domain`, host-only when unset, for 30 days
- [ ] #2 A sign-in link works for 15 minutes and an invite for 7 days; a used, cancelled or expired link answers identity.link.invalid
- [ ] #3 DELETE /identity/sessions/current ends the session and clears the cookie
- [ ] #4 A session in use is touched at most once an hour, refreshing its cookie, and one unused for 30 days has ended
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Domain: `MagicLink.use(now)`, `isLive(now)`, `isDead(now)`, refusing a link that isn't live with `identity.link.invalid` (`IdentityErrors.LINK_INVALID`). `Session` with `open(person, tokenHash, userAgent, now)`, `touch(now)` (true at most once an hour), `end(now)` and `isActive(now)` (ended, or 30 days without use).
- Persistence: `V4__create_session.sql` (`identity.session`, `token_hash` unique, index on `person_id`), added to `TenancyRulesTest`'s tables without `account_id`; the jOOQ classes regenerated. `MagicLinkRepository.findByTokenHash`; `SessionRepository` (`findByTokenHash`, `lock`, `insert`, `update`) and `JooqSessionRepository`.
- `SessionStore` (`@Transactional`, `@OutsideAccount`): `signIn(token, userAgent)` finds the link by the token's hash, `use`s it, saves it with the version check (a lost check is `identity.link.invalid`), opens a session with a new token and answers it with its expiry; `signOut(session)` and `touch(session)` lock the session row, decide again under the lock, then update. `SessionReader.active(tokenHash)`.
- `SignIn` and `SignOut` command use cases, outside any account.
- `SessionFilter`, in the everything-else chain after `StrayApiKeyFilter`: the `lume_session` cookie, or `Authorization: Bearer`; an active session becomes `PersonActor(person, session)`; anything else sent is a 401, `auth.required`. It touches through `SessionStore` at most hourly, and refreshes the cookie when it does, only if the token came as the cookie.
- `IdentityController`: `POST /identity/sessions` (`SignInRequest`), 204 with `lume_session` (`HttpOnly`, `Secure`, `SameSite=Lax`, 30 days, on `lume.web.cookie-domain`, host-only when unset); `DELETE /identity/sessions/current`, 204 clearing it. The user agent is read from the request: empty when missing, cut to 512 characters. The spec regenerated.
- Fixtures: `signedIn(person)` signs in the real way and returns a `Consumer<HttpHeaders>` setting the cookie, used as `.headers(signedIn(owner))`.
- Tests: use case tests for signing in (the link used, a session opened with the user agent), each refusal row (no link, requested, used, cancelled, expired; two simultaneous sign-ins), the 15-minute and 7-day lifetimes, signing out (other sessions stay), and the 30-day end (`TestClock`, `@Isolated`); filter tests for the cookie, Bearer, a bad token's 401, the hourly touch and the cookie's refresh; web tests for the cookie's attributes and its clearing.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: `signOut` and `touch` lock the session row (`SessionRepository.lock`) and decide again under it. Without the lock, two requests crossing the hour mark together both touch, and the loser's version check fails as a 500; and a touch without a version check could write back a signed-out session as active.
- Agreed: the user agent is kept, an empty string when the header is missing and cut to 512 characters.
- Agreed: the cookie is refreshed on a touch only when the token came as the cookie, not as `Authorization: Bearer`.
- Agreed: `signedIn(person)` is a `Consumer<HttpHeaders>`, since web tests use `RestTestClient`, which has no `RequestPostProcessor`.
<!-- SECTION:NOTES:END -->
