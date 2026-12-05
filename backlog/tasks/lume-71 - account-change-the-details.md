---
id: LUME-71
title: 'account: change the details'
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-05T01:28:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-70
type: feature
project: lume-api
ordinal: 71000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 4: Account details.

Built from: lume-api docs/modules/account/use-cases/change-account-details.md, modules/platform/web/changes.md, patterns/commands.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 PATCH /accounts/{accountId} changes the name and the WhatsApp contact for an owner; `whatsapp: null` removes it
- [x] #2 It carries the version the client read; a stale one answers 409 conflict.stale
- [x] #3 An invalid value is refused on its field with the codes in use-cases/change-account-details.md
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/modules/account/use-cases/change-account-details.md`, `platform/web/changes.md`, `patterns/commands.md` (Versions) and `patterns/requests.md` (Changes). The docs already describe this use case; the code follows them.

- **Domain**: `Account.name` and `Account.whatsapp` become privately settable; `changeDetails(name, whatsapp): Boolean` sets both and answers whether either changed.
- **Store**: `AccountStore.changeDetails(@InAccount id, version, name: Change<AccountName>, whatsapp: Change<PhoneNumber?>): Account`, `@Transactional`. It `find`s the account (no lock: this command replaces what the person saw, so it carries a version), refuses a missing one with `account.account.not_found`, a different version with `Conflict(conflict.stale)`, resolves each `Change` with `or`, calls `changeDetails`, and updates only when it changed something; an update that loses the version race is also `conflict.stale`. A patch that changes nothing still checks the version and writes nothing.
- **Use case**: `ChangeAccountDetails : CommandUseCase<Command, AccountView>`, permission `DETAILS_CHANGE`; builds the view as `GetAccount` does (logo URL, the caller's permissions).
- **Web**: `ChangeAccountDetailsRequest(version: Long, name: Change<String>, whatsapp: Change<String?>)`, with `name` referring to `account.name` and `whatsapp` to a new `account.whatsapp` value schema (pattern from `PhoneNumber`, spaces allowed, as `platform/web/openapi.md` lists). `PATCH /accounts/{accountId}` in `AccountController`, accepting `application/json` and `application/merge-patch+json`, building each field through `Fields.change` and refusing with `@Refuses` the codes in the use case's table and `conflict.stale`.
- **Tests**:
  - `AccountTest`: `changeDetails` answers whether anything changed.
  - `ChangeAccountDetailsTest` (use case): name and WhatsApp changed with the version raised and logged under `account:details:change`; `null` WhatsApp removes it; left-out fields kept; a no-op writes nothing; a stale version is `conflict.stale` and writes nothing; a member without the permission is refused.
  - `ChangeAccountDetailsWebTest`: 200 with the account view for an owner; `whatsapp: null` clears it; stale → 409 `conflict.stale`; each invalid value refused on its field (`name` too long, `null`, blank; `whatsapp` not international).
- **Docs**: the account module's layer files and the use case's file updated wherever the code differs from them (e.g. the request's `Change<String?>` for WhatsApp).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `Account.name` and `whatsapp` are now `var` with private setters, changed only through `changeDetails`.
- The store's find-and-check-version is a private `findAt(id, version)`, kept apart because detekt's `ThrowsCount` caps a function at two throws; the logo commands will use it too.
- A fresh review found that `JooqAccountRepository.update` skipped the version check when the stored row already held the same details. So a patch that lost the race to an identical change answered 200 at the newer version. `update` now answers false whenever the stored version isn't the account's, whether or not the row changed. `AccountRepositoryTest` covers it.
- The idempotency hash of the new command, the first to carry a `Change` of value classes, is pinned by a web test: the same key with another WhatsApp is `command.id_reused`.
- After an update the store reads the account again, so the view answers the raised version.
- `ChangeAccountDetailsRequest.whatsapp` is `Change<String?>` (the web doc's diagram said `Change<String>`), so the spec marks it nullable and `Fields.change` lets `null` through as a clear; `name` stays `Change<String>`, so `null` is refused as `account.name.required`.
- `PhoneNumber.SPEC_PATTERN` (`^ *\+ *[1-9]( *[0-9]){7,14} *$`) is the domain rule with spaces allowed anywhere, since `PhoneNumber.of` removes every space. The new `account.whatsapp` schema shows in both specs, as every value schema does.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/42
<!-- SECTION:FINAL_SUMMARY:END -->
