---
id: LUME-230
title: 'account: claim the address'
status: To Do
assignee: []
created_date: '2026-12-15T00:44:27Z'
labels:
  - console
milestone: m-3
dependencies:
  - LUME-229
type: feature
project: lume-api
ordinal: 188000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Shared catalogue, The seller chooses the address.

Built from account `use-cases/claim-address.md`, `domain.md` (`claimAddress`), `application.md` (`claimAddress` with no version, `ADDRESS_CLAIM`), `persistence.md` (the upsert, `public_address_address_key` as `account.address.taken`), `web.md` (`ClaimAddressRequest`).

The class diagram it carries:

```mermaid
classDiagram
  class AccountController {
    +PUT /accounts/[accountId]/address
  }
  class ClaimAddressRequest {
    +String address
  }
  class ClaimAddress {
    <<CommandUseCase>>
    +permission ADDRESS_CLAIM
    +execute(Command) AccountView
  }
  class ClaimAddress_Command {
    +AccountId account
    +PublicAddress address
  }
  class AccountPermissions {
    <<enumeration>>
    ADDRESS_CLAIM  OWNER
  }
  class AccountStore {
    +claimAddress(@InAccount id, address) Account
  }
  class Account {
    +claimAddress(address) Boolean
  }
  class AccountRepository {
    +update(account, now) Boolean  upserts public_address on account_id
  }
  AccountController ..> ClaimAddressRequest
  AccountController ..> ClaimAddress_Command
  ClaimAddress ..> ClaimAddress_Command
  ClaimAddress --> AccountStore
  ClaimAddress --> AccountAccess
  ClaimAddress ..> AccountView : AccountView.from(account, logoUrl, permissions)
  AccountStore --> AccountRepository
  AccountStore ..> Account
```

The sequence diagram is `claim-address.md`'s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An owner's `PUT /accounts/{accountId}/address` sets the address and answers the account with it; someone who isn't a member is refused
- [ ] #2 An invalid address is refused on `address` with `account.address.invalid`, one of lume's own words with `account.address.reserved`, and another account's with `account.address.taken`
- [ ] #3 Claiming a new address frees the old one at once: another account can claim it straight after
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
