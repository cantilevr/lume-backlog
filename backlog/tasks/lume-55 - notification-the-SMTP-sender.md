---
id: LUME-55
title: 'notification: the SMTP sender'
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-03T18:14:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-54
type: feature
project: lume-api
ordinal: 55000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account. The end-to-end tests read the email from Mailpit, which only speaks SMTP.

Built from: lume-api docs/modules/notification/adapters.md, docs/configuration.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 With `lume.email.sender` set to `smtp`, the same email goes to `spring.mail.host` and `spring.mail.port`; with `resend`, through Resend
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/modules/notification/adapters.md` and `docs/configuration.md`.

- Add `spring-boot-starter-mail`. Spring Boot makes a `JavaMailSender` only when `spring.mail.host` is set, so production (`resend`) is unchanged.
- `SmtpConfig` in `adapter/smtp/`, only when `lume.email.sender` is `smtp`, makes `SmtpEmailSender` from the `JavaMailSender`, `lume.email.from` and `OutsideCalls`. With `smtp` and no `spring.mail.host`, the app doesn't start.
- `SmtpEmailSender` sends the `OutgoingEmail` as a UTF-8 multipart/alternative message: from `lume.email.from`, to the address, the subject, the text and the HTML. A failure throws, so the delivery is retried, as Resend's does.
- Each send writes its outside-call line through `OutsideCalls`: service `smtp`, operation `send_email`, done or failed, no status or external id.
- SMTP has no idempotency key; a retried delivery may arrive twice. It is only used in the end-to-end tests and locally, so this is noted in `adapters.md` and left.

**Tests**
- Adapter test against Mailpit (`axllent/mailpit`, pinned) from Testcontainers: the email arrives with its from, to, subject, text and HTML, read back through Mailpit's API, and writes a done line; with no SMTP server at the address (`localhost:1`), it throws after a failed line.
- A context test: with `smtp` the `EmailSender` is `SmtpEmailSender`, with `resend` it is `ResendEmailSender`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: Mailpit is the SMTP stand-in for the adapter test; `SmtpEmailSender` writes outside-call lines (`smtp` / `send_email`); a duplicate after a retry is accepted.
- JavaMail waits forever by default, so `application.yaml` sets `spring.mail.properties` to wait 5 seconds to connect and 10 to read and write, as Resend's client does. They do nothing in production, where no `spring.mail.host` is set.
- Spring Boot's mail health contributor comes with the `JavaMailSender`, so with `smtp` it is in the full health; the readiness and public groups name their contributors, so it doesn't change them.
- The failure test points the sender at `localhost:1`, as `R2FileStoreTest` does, instead of stopping the shared Mailpit.
- `EmailSenderChoiceTest` loads `application.yaml`, so it checks the SMTP timeouts the API really runs with.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/37
<!-- SECTION:FINAL_SUMMARY:END -->
