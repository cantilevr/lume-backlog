---
id: LUME-45
title: 'notification: send the sign-in email'
status: In Review
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-02T19:23:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-44
type: feature
project: lume-api
ordinal: 45000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: lume-api docs/modules/notification/README.md, use-cases/send-sign-in-email.md, adapters.md; modules/platform/observability/logging.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 On SignInLinkRequested, the email goes out through Resend in the person's language, from `lume.email.from`, with the link `lume.web.sign-in-url#token=...`
- [ ] #2 An invite's email names the account, from AccountApi.get
- [ ] #3 A link cancelled before sending sends nothing; a Resend failure throws, so the delivery is retried
- [ ] #4 The call to Resend writes its outside-call line and lume.outside.call
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
`notification` sends its first email: on `SignInLinkRequested`, `SendSignInEmail` issues the link, fills the kind's template in the person's language and sends it through Resend. A listener's command outside any account now runs under the event's derived id, as a claimed one does.

- **The listener**: `SignInLinkListener` in `adapter/event/`, `@Listener("notification:send-sign-in-email")`, sends `SendSignInEmail.Command(person, link, purpose, account)`.
- **The use case**: `SendSignInEmail`, permission `notification:sign-in-emails:send`, held by the system (`NotificationPermissions`). It calls `LinkIssuer.issue` (`IdentityApi.issueLink`, `@Transactional @OutsideAccount`); none means the link was cancelled, so it stops. Then `Recipients.person` and, for an invite, `Recipients.accountName` (`AccountApi.get`, `@InAccount`), and `EmailComposer.compose`, which fills `EmailTemplates` with `name`, `accountName` and `link` = `lume.web.sign-in-url#token=<token>`. It sends outside any transaction.
- **The domain**: `OutgoingEmail` (to, subject, html, text, link, issuedAt); its `idempotencyKey()` is `sign-in-email:<link uuid>:<issuedAt in epoch microseconds>`; its `toString()` leaves out the html and text, which hold the token.
- **Resend**: `ResendEmailSender` in `adapter/resend/`, through Spring's `RestClient` (connect 5s, read 10s): `POST https://api.resend.com/emails` with the bearer key and `Idempotency-Key`, from `lume.email.from`. Every call writes its outside-call line through `OutsideCalls` (`resend`, `send_email`, `external_id` Resend's id); any failure (4xx, 5xx, a timeout) throws, so the delivery is retried, WARN each time and ERROR on the 10th (agreed in chat).
- **Settings**: `EmailSettings` (`lume.email.*`) and the sign-in URL; `ResendEmailSender` is the bean only when `lume.email.sender` is `resend`. The tests set `fake`, and `FakeEmailSender` is imported in the test base classes, as `FakeFileStore` is (agreed in chat).
- **Platform** (agreed in chat): the `Dispatcher` gives a command that doesn't name its account the `CurrentCall`'s id when a listener sent it (the call has `causedBy`), and a fresh one otherwise, so web requests still ignore `Idempotency-Key` there. When such a command's writing transaction inserts its `written` row and the id is already there, it's refused as `Conflict(command.already_done)`, which `Listening` logs as skipped.
- **Tests**: use case tests publish `SignInLinkRequested` for a link made with identity's builders and wait with `Scenario`: a sign-in email in PT and EN, an invite naming the account, a cancelled link sending nothing, a failing sender failing the delivery. A WireMock test for `ResendEmailSender`: the request, the done and failed outside-call lines and `lume.outside.call`. Platform tests against the fake module: a listener's command outside an account runs under the derived id; its redelivery after a write is skipped as already done, writing once; a web command outside an account gets a fresh id.
- **Docs**: `dispatcher.md`, `patterns/commands.md`, `command-log.md` and `patterns/events.md` get the derived id; the notification docs follow the code.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Spring Boot 4 has no `RestClient.Builder` bean here (no `spring-boot-restclient` module), so `ResendConfig` builds the client from `RestClient.builder()` with the `ObservationRegistry`, which keeps the Resend call a span in the listener's trace.
- The client speaks HTTP/1.1: the JDK client's cleartext HTTP/2 upgrade is reset by WireMock, and one small POST gains nothing from HTTP/2.
- The operation is `send_email`, in the snake case R2's operations use (`head_object`).
- `EmailSettings.resendApiKey` is optional, as the SMTP sender won't need it; with `resend` and no key, the API doesn't start, naming the setting.
- A listener's call is told apart from a request's by `CurrentCall.causedBy`, which only `Listening` sets.
- Once the listener exists, inviting in identity's tests issues the link in the background, which raced the tests that read a link's hash or count row locks. Those now take a link from `PersonBuilder.aRequestedLink`, which publishes nothing; `cancelLink` cancels one. The invite test no longer checks that the link's hash is empty.
- `FakeEmailSender` is imported by `TestDatabase`, which every Spring test imports, and the test configuration sets `lume.email.sender: fake`, so no test context has a real sender.
- `openapi.json`'s `Permission` enum now lists `notification:sign-in-emails:send`: it lists every use case's permission, the system's included.
- The listener test waits with awaitility's `eventually`, as `platform`'s event tests do, though `patterns/testing.md` says Spring Modulith's `Scenario`.
- Detekt's "19 compiler errors found during analysis" was there before this task.
<!-- SECTION:NOTES:END -->
