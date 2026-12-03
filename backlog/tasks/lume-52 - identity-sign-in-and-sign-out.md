---
id: LUME-52
title: 'identity: sign in and sign out'
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-03T16:07:00Z'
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
- [x] #1 POST /identity/sessions with a live link's token marks it used and sets the `lume_session` cookie on `lume.web.cookie-domain`, host-only when unset, for 30 days
- [x] #2 A sign-in link works for 15 minutes and an invite for 7 days; a used, cancelled or expired link answers identity.link.invalid
- [x] #3 DELETE /identity/sessions/current ends the session and clears the cookie
- [x] #4 A session in use is touched at most once an hour, refreshing its cookie, and one unused for 30 days has ended
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Domain: `MagicLink.use(now)` and `isLive(now)`, refusing a link that isn't live with `identity.link.invalid` (`IdentityErrors.LINK_INVALID`). `Session` with `open(person, tokenHash, userAgent, now)`, `isTouchDue(now)`, `touch(now)` (true at most once an hour), `end(now)` and `isActive(now)` (ended, or 30 days without use). `Token.parse(raw)`.
- Persistence: `V4__create_session.sql` (`identity.session`, `token_hash` unique), added to `TenancyRulesTest`'s tables without `account_id`; the jOOQ classes regenerated. `MagicLinkRepository.findByTokenHash`; `SessionRepository` (`findByTokenHash`, `lock`, `insert`, `update`) and `JooqSessionRepository`.
- `SessionStore` (`@Transactional`, `@OutsideAccount`): `signIn(token, userAgent)` finds the link by the token's hash, `use`s it, saves it with the version check (a lost check is `identity.link.invalid`), opens a session with a new token and answers it with its expiry; `signOut(session)` and `touch(session)` lock the session row, decide again under the lock, then update. `SessionReader.active(tokenHash)`.
- `SignIn` and `SignOut` command use cases, outside any account.
- `SessionFilter`, in the everything-else chain after `StrayApiKeyFilter`: the `lume_session` cookie, or `Authorization: Bearer`; an active session becomes `PersonActor(person, session)`; anything else sent is a 401, `auth.required`. When a touch is due it touches through `SessionStore`, and refreshes the cookie only if the token came as the cookie.
- `IdentityController`: `POST /identity/sessions` (`SignInRequest`), 204 with `lume_session` (`HttpOnly`, `Secure`, `SameSite=Lax`, `Path=/`, 30 days, on `lume.web.cookie-domain`, host-only when unset); `DELETE /identity/sessions/current`, 204 clearing it. The user agent is read from the request: empty when missing, cut to 512 characters. The spec regenerated.
- platform: `Unauthenticated`, a refusal answered 401; `Admission` answers the anonymous actor without the permission with it, `auth.required`.
- Fixtures: `SessionBuilder` (`signedIn(person)` as a `Consumer<HttpHeaders>`, `signIn`, `aLiveLink`, `issueAgain`, `sessionOf`, `withCookie`); `LinkRows.signingInHeld`.
- Tests: `SessionCookieTest` for the configured domain and host-only; domain tests for `Session` and `MagicLink.use`; use case tests for signing in, each refusal row, two simultaneous sign-ins, the 15-minute and 7-day lifetimes (`TestClock`, `@Isolated`), and signing out; filter tests for the cookie, Bearer, a bad token's 401, admin ignoring a session, the hourly touch and cookie refresh, and the 30-day end; web tests for the cookie's attributes and its clearing.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: `signOut` and `touch` lock the session row (`SessionRepository.lock`) and decide again under it. Without the lock, two requests crossing the hour mark together both touch, and the loser's version check fails as a 500; and a touch with no version check could write a signed-out session back as active.
- Agreed: the user agent is kept, an empty string when the header is missing and cut to 512 characters (a check on the column too).
- Agreed: the cookie is refreshed on a touch only when the token came as the cookie, not as `Authorization: Bearer`.
- Agreed: the session fixture is a `Consumer<HttpHeaders>`, since web tests use `RestTestClient`, which has no `RequestPostProcessor`. Its class is `SessionBuilder`, not `SignedIn`: detekt refuses a member named after its class.
- Agreed: no refusal answered 401, so platform gains `Unauthenticated` (`ProblemHandler` answers it 401 with its code; the command log stores it as `unauthenticated` for a replay). `MagicLink.use` throws it.
- Agreed: `Admission` refuses the `AnonymousActor` without the permission with `Unauthenticated`, `auth.required`, as `errors.md` already says for no credentials; a signed-in actor still gets 403 `access.denied`. Sign-out's controller refuses the same way before building its command, since it needs the actor's session.
- `SessionFilter` checks `isTouchDue` on the session it read before calling `SessionStore.touch`, so a request opens no write transaction and takes no lock unless an hour has passed.
- `signIn` reads the link without a lock: two simultaneous sign-ins both pass `use`, and the second's version-checked update waits for the first's row, matches nothing, and is refused. `SignInTest` "when another sign-in with the token used the link first" holds the first open until the second waits on it.
- A requested link has no token, so the "requested only" refusal can't be reached through the use case: it's `MagicLinkTest` "refuses a requested link". The use case test covers the old token of a link issued again instead.
- A sign-in `token` that isn't a token's form (43 base64url characters) is refused as `identity.link.invalid` by the controller, like a token no link has.
- `MagicLink.isDead` and `SessionRepository.deleteEnded` are left for LUME-75's sweeps.
- From review, agreed: a 401 for a dead token sent as the cookie also clears the cookie. The cookie is `HttpOnly`, so Console can't remove it, and every request, signing in included, would be refused until it expired. Ways to get one: a slow request in another tab refreshing the cookie after sign-out cleared it, a lost sign-out answer, or a second `lume_session` cookie.
- From review, agreed: signing in while signed in ends the session the browser held (`SignIn.Command.replacing`, from the `PersonActor`), in the same transaction, since nothing can reach it once its cookie is replaced.
- From review: `Bearer` is matched in any case, as HTTP's auth schemes are; `User-Agent` is kept out of the spec, so the clients don't expose it.
- From review: tests for a sign-out waiting on a touch (the session still ends), a touch waiting on a sign-out (it doesn't write the session back), and two touches (the second finds it isn't due). The missing `User-Agent` is tested over a plain socket, since the test clients always send one.
- From review, agreed: sign-in and sign-out replace the `Set-Cookie` the filter added when the hourly touch falls on the same request (`setHeader`, not `addHeader`), so an answer never sets `lume_session` twice. `SignInWebTest` and `SignOutWebTest` "When the hourly touch is due" fail with `addHeader`.
- A browser with a dead cookie that opens a link still gets one 401 `auth.required` on that first sign-in, which clears the cookie; the link isn't used, so opening it again works.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/34
<!-- SECTION:FINAL_SUMMARY:END -->
