---
id: LUME-56
title: 'account: my accounts, and one account'
status: In Progress
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-03T18:59:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-55
type: feature
project: lume-api
ordinal: 56000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-api docs/modules/account/use-cases/list-my-accounts.md, get-account.md; modules/platform/web/paging.md, patterns/paging.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 GET /accounts lists the signed-in person's accounts (IdentityApi.accountsOf), paged with a cursor: the first paged endpoint
- [ ] #2 GET /accounts/{accountId} returns the account with the caller's permissions there (PermissionGate.granted), and refuses anyone outside it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Paging doesn't exist yet, so this task builds it in `platform/web`, along with both account endpoints.

- **Paging (`platform/web`)**
  - `PageRequest`, built from `?after` and `?limit`: 50 by default, 1 to 200.
  - `Cursor`, base64url of the sort, the filters, and the last item's sort values and id. A damaged cursor, or one from another sort or other filters, is refused.
  - `Page<T>` is a use case's result. `PageResponse<T>` is what goes over the wire, named `<Item>Page` in the spec (`AccountResponsePage`) by a springdoc customiser.
  - Refusals: `request.invalid`, with `paging.limit.invalid` (`min`, `max`) on `limit` or `paging.cursor.invalid` on `after`, both in `PlatformErrors`.
  - Query parameters a list doesn't declare are ignored. The paging pattern changes to say so.
- **identity**
  - `accountsOf(person)` through `MembershipRepository`, `PersonReader` (`@OutsideAccount`), `IdentityApi` and `IdentityApiImpl`.
- **account**
  - `AccountAccess.permissionsOf(actor, account)` calls `PermissionGate.granted`, then drops the permissions of products that are off.
  - `AccountView.from(account, logoUrl, permissions)`.
  - `AccountReader.idsOf(person)` (`@OutsideAccount`).
  - `GetAccount` (`ForAccount`, `ACCOUNTS_VIEW`).
  - `ListMyAccounts` (`ACCOUNTS_LIST_MINE`): reads each account in its own transaction, sorts by name with a Portuguese `Collator` that ignores case and accents, breaks ties on id, and cuts the page after the cursor.
  - `AccountController`: `GET /accounts` answers an `AccountResponsePage`, and `GET /accounts/{accountId}` answers an `AccountResponse`. List items reuse `AccountResponse`, `whatsapp` included.
- **Tests**
  - Use case tests: the person's accounts with their permissions, paging across pages with the cursor, a person with no accounts, and another person's account left out. `GetAccount`'s view and permissions, a 403 for a non-member, and a 403 for the admin.
  - Domain tests for `Cursor` and `PageRequest`.
  - One web test per endpoint, with a 422 on `limit`.
  - The regenerated `openapi.json`.
- **Docs**
  - `list-my-accounts.md`, `get-account.md`, account's `application.md` and `web.md`, identity's layer files, `platform/web/paging.md`, `patterns/paging.md` (unknown parameters are ignored), and `errors.md` (the paging codes).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed in chat before building:
  - The paging codes are `paging.limit.invalid` and `paging.cursor.invalid`.
  - List items reuse `AccountResponse`, `whatsapp` included.
  - Names sort with Portuguese collation that ignores case and accents, ties broken by id. LUME-68's SQL sort should match it.
  - Undeclared query parameters are ignored, not refused.
<!-- SECTION:NOTES:END -->
