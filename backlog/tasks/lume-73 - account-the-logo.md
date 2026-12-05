---
id: LUME-73
title: 'account: the logo'
status: In Review
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-05T08:38:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-72
type: feature
project: lume-api
ordinal: 73000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 5: The logo.

Built from: lume-api docs/modules/account/use-cases/prepare-logo-upload.md, change-logo.md, remove-logo.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 POST /accounts/{accountId}/logo/upload returns an upload; PUT /accounts/{accountId}/logo accepts it; DELETE removes the logo
- [ ] #2 A file that isn't PNG, JPEG or WebP, or is over 2 MB, is refused on its field; a key from another account counts as not uploaded
- [ ] #3 GET /accounts/{accountId} returns the logo's URL on files.lumeserve.com
- [ ] #4 When R2 times out or answers 5xx, the request answers 503 server.unavailable, without Retry-After, through a new Unavailable refusal
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/modules/account/use-cases/prepare-logo-upload.md`, `change-logo.md`, `remove-logo.md`, `patterns/files.md`, `platform/files/files.md`, `platform/error/errors.md` and `platform/command/command-log.md`. Decisions agreed in chat before building are marked *(agreed)*.

- **Errors**: `AccountErrors.LOGO_WRONG_TYPE`, `LOGO_TOO_LARGE`, `LOGO_NOT_UPLOADED`. A new `Unavailable` refusal in `platform/error`, answered by `ProblemHandler` as 503 `server.unavailable` with no `Retry-After`; the code is in `PlatformErrors` but not in `all`, so only endpoints that touch R2 list it in `@Refuses`, as the paging codes are.
- **R2**: `R2FileStore` throws `Unavailable` when R2 times out, answers 5xx, or can't be reached (connection refused or reset, DNS) *(agreed)*; other 4xx still fail as 500. `FilesConfig` gives the S3 client timeouts: connect 2 s, each attempt 3 s, each call 8 s, with the SDK's standard retries (3 attempts) *(agreed)*.
- **The claim**: when a command throws `Unavailable`, `CommandClaims` releases its claim: it deletes the row while it's still `running` under this run, so the client's retry with the same key runs the command again *(agreed)*. A `written` row is never touched. Event listeners retry `Unavailable` as they do `TryLater`.
- **Domain**: `Account.changeLogo(key)` and `removeLogo()`, each answering whether anything changed.
- **`LogoFiles`**: the logo's `FileRules` (PNG, JPEG, WebP; 2 MB). `prepareUpload` checks the declared type and size, signs a pending key for 10 minutes with the canonical media type, and answers the `Upload`. `accept` refuses a key that isn't exactly `pending/accounts/<this account>/<uuid>` *(agreed)*, describes it, checks it with the rules, and copies that version to `accounts/<id>/account/<uuid>.<ext>`. A missing, replaced or foreign file is `account.logo.not_uploaded`.
- **Store**: `AccountStore.changeLogo(id, version, key)` and `removeLogo(id, version)`, through `findAt` as `changeDetails` does; removing when there's no logo writes nothing.
- **Use cases**: `PrepareLogoUpload` (query), `ChangeLogo` and `RemoveLogo` (commands), each answering as their doc says.
- **Web**: `POST /accounts/{accountId}/logo/upload`, `PUT /accounts/{accountId}/logo`, `DELETE /accounts/{accountId}/logo?version=`, with `PrepareLogoUploadRequest`, `ChangeLogoRequest` and `UploadResponse`. Refusals sit on the fields `contentType`, `size` and `key`. No value schemas for the logo's fields (see the notes).
- **Tests**: use-case tests with `FakeFileStore`; web tests per endpoint; `R2FileStore` against WireMock answering 503 and answering too late; `CommandClaims` releasing the claim on `Unavailable`; `GetAccount` answering the logo's URL from `lume.files.public-base-url`.
- **Docs**: the account module's layer and use-case files, `files.md`, `errors.md`, `command-log.md` and `dispatcher.md` updated to match.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **No spec schemas for the logo's fields.** The plan proposed `account.logo.content_type` and `account.logo.size` value schemas. They were dropped: a value schema's codes must follow its name and the rule broken (`<schema>.invalid`, `.too_long`; `platform/web/openapi.md`, checked by a test), and the logo's codes are `account.logo.wrong_type` and `too_large`. So the generated client doesn't check type or size before sending, and Console checks them from the refusal.
- `Unavailable` keeps the SDK's failure as its cause; `OutsideCalls` already logs and times the call as `failed`.
- `CommandClaims.runAndFinish` now settles a failure in `settle(...)`: `TryLater` leaves the row, `Unavailable` calls the new `CommandLog.release`, any other refusal is stored. It's a helper because detekt's `ThrowsCount` and `InstanceOfCheckForException` refused both the extra catch block and an `if` inside one.
- `JooqCommandLog.release` deletes only `where id = ? and run = ? and state = 'running'`: a row taken over by another run, or already written, is left alone.
- The S3 SDK's connect timeout is already 2 s by default, so `FilesConfig` sets only the attempt timeout (3 s), the call timeout (8 s) and `maxAttempts(3)`.
- The signed upload uses the detected `FileType`'s media type, not the raw `contentType`, so `" IMAGE/WebP "` signs `image/webp`.
- `AccountStore`'s change-and-save tail is now a private `save(account, changed)`, shared by `changeDetails`, `changeLogo` and `removeLogo`.
- `Account.logo` is now a `var` with a private setter, changed through `changeLogo` and `removeLogo`.
- `FakeFileStore` gained, per key, `unavailableAt` (its `describe` throws `Unavailable`) and `replacedOnceDescribed` (the file is replaced right after it's described, so the copy's ETag check fails), and records each key's signed type, `signedTypeOf`. Being per key, they don't leak into tests running beside them.
- A fresh review found that `DELETE /accounts/{id}/logo` without `?version=`, the API's first required query value, answered 500. `ProblemHandler` now answers a missing required query value as 400 `request.malformed`, on that parameter.
- An `IOException` while reading the ranged `GET`'s 16 bytes is `Unavailable` too, since that read is outside the SDK call.
- An R2 outage counts as `refused` in `lume.use_case`, not `failed`, being a refusal; `lume.outside.call` shows it as `failed`. Written in `errors.md`.
- Not changed: if storing or releasing the claim itself fails (the database down), that failure replaces the refusal; `finish` already behaved so.
- The fixture `Recorder.write` builds its failure, then throws once, for detekt's `ThrowsCount`, with a new `Ending.UNAVAILABLE`.
<!-- SECTION:NOTES:END -->
