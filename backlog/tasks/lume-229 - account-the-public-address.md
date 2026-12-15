---
id: LUME-229
title: 'account: the public address'
status: To Do
assignee: []
created_date: '2026-12-15T00:44:24Z'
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
