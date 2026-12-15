---
id: LUME-229
title: 'account: the public address'
status: In Review
assignee: []
created_date: '2026-12-15T00:44:24Z'
updated_date: '2026-12-15T15:26:00Z'
labels:
  - console
milestone: m-3
dependencies: []
type: feature
project: lume-api
ordinal: 187000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Shared catalogue, The seller chooses the address.

Built from account `domain.md` (`PublicAddress`, `Account.address`), `persistence.md` (`account.public_address`: one row per account, `address` unique across lume, readable across accounts), `application.md` (the error codes), `web.md` (`AccountResponse.address`; `account.address` in the spec with `PublicAddress.SPEC_PATTERN`), `use-cases/get-account.md`.

The class diagram it carries:

```mermaid
classDiagram
  class Account {
    +PublicAddress? address
  }
  class PublicAddress {
    <<value class>>
    +String value
    +of(raw)$ PublicAddress
    +parse(raw)$ PublicAddress?
    +RESERVED$
    +SPEC_PATTERN$
  }
  class AccountRepository {
    +find(id) Account?  reads public_address
    +lock(id) Account?  reads public_address
    +page(request) Page~Account~  reads public_address
  }
  class AccountView {
    +String? address
  }
  class AccountResponse {
    +String? address
  }
  class AccountErrors {
    ADDRESS_INVALID  account.address.invalid
    ADDRESS_RESERVED  account.address.reserved
    ADDRESS_TAKEN  account.address.taken
  }
  Account --> PublicAddress
  AccountView ..> Account : from(account, logoUrl, permissions)
  AccountResponse ..> AccountView
```

The sequence diagram is `get-account.md`'s; its flow doesn't change.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Getting an account answers its `address`, or none when it has none
- [ ] #2 The spec's `account.address` schema carries the address's pattern and its length, 3 to 40, and `account.address.invalid`
- [ ] #3 `PublicAddress.of` trims and lowercases, refuses an invalid address with `account.address.invalid` and one of lume's own words with `account.address.reserved`; `parse` answers none instead of refusing
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- **Domain**: `PublicAddress`, a value class in `account/internal/core/domain/`. `of(raw)` trims and lowercases, then accepts 3 to 40 lowercase letters, digits and single hyphens, not starting or ending with one, else `account.address.invalid` (blank and `null` included); a word in `RESERVED` (every `Module`'s key, and `www`, `api`, `admin`, `app`, `console`, `files`, `help`, `status`, `mail`, `static`, `assets`) is `account.address.reserved`. `parse(raw)` answers none instead of refusing. `SPEC_PATTERN` is the same rule with uppercase and surrounding spaces allowed. `AccountErrors` gains `ADDRESS_INVALID`, `ADDRESS_RESERVED`, `ADDRESS_TAKEN`.
- `Account` gains `address: PublicAddress?`; `Account.open` opens without one. `claimAddress` is LUME-230's.
- **Persistence**: account migration `V4__create_public_address.sql`: `account.public_address` (`account_id` unique, referencing `account.account`; `id` default `uuidv7()`; `address` unique as `public_address_address_key`; `claimed_at`), primary key `(account_id, id)`, standard policy and history trigger from `afterMigrate.sql`, plus `across_accounts` for select. jOOQ classes regenerated. `find`, `lock` and `page` read the address (`page` through a sub-select, as products and languages); `insert` writes it when the account has one, claimed when the account opened.
- **Application/web**: `AccountView.address` and `AccountResponse.address` (required, nullable, referring to `account.address`); `AccountValueSchemas` declares `account.address` with `SPEC_PATTERN`, `minLength`/`maxLength` 3/40 and every code `account.address.invalid`, checked in `AccountValueSchemasTest`. Spec regenerated.
- **Fixtures**: `anAccount(address = ...)`.
- **Tests**: `PublicAddressTest` (AC #3), `AccountValueSchemasTest` and the spec (AC #2), `AccountRepositoryTest` reading the address back through `find`, `lock` and `page`, a policy test that another account's address is readable but not writable, and `AccountWebTest` / `GetAccountTest` answering the address or `null` (AC #1).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `AccountResponse.address` is a plain required, nullable string, not a `$ref` to `account.address`: springdoc writes a `$ref` as is, so a nullable field referring to the schema would come out non-nullable in the generated client (see `platform/web/openapi.md`). `ClaimAddressRequest.address` (LUME-230) is the field that refers to it.
- The spec carries the length inside `SPEC_PATTERN` (a lookahead built from `PublicAddress.MIN` and `MAX`), as web.md says, not as `minLength`/`maxLength`: those would count the surrounding spaces the pattern allows and the API trims, so `"ab "` would pass the client and fail the API. The codes are `required` and `invalid`, both `account.address.invalid`.
- The repository reads the address with one scalar sub-select, shared by `find`, `lock` and `page`; `for update` locks only the account's row, since a sub-select in the select list isn't locked. This kept `JooqAccountRepository` within detekt's 20 functions.
- `insert` writes the address claimed when the account opened; only the fixture inserts an account with one until claiming comes.
- **Open, for the user (from review):** a stored address is read back through `PublicAddress.of`, as names and WhatsApp numbers are. If a word is later added to `RESERVED` (a new `Module`'s key, say) while an account holds it, `find`, `lock` and `page` throw for that account: its `GET`, every command on it, and the admin page holding it fail. Nothing can reach that state yet, since only `claimAddress` (LUME-230) gives a real account an address. Options: read stored rows without the reserved check (a wrap-only factory), or make adding a reserved word come with a migration that frees its holders. The docs don't settle it, so it needs deciding before LUME-230 lands.
- Added `AccountBuilder.lock` so the repository test reads through `lock` too.
<!-- SECTION:NOTES:END -->
