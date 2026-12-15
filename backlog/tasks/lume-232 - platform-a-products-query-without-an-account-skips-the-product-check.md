---
id: LUME-232
title: 'platform: a product''s query without an account skips the product check'
status: Done
assignee: []
created_date: '2026-12-15T00:44:32Z'
updated_date: '2026-12-15T15:45:00Z'
labels:
  - cellar
milestone: m-3
dependencies: []
type: feature
project: lume-api
ordinal: 190000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Shared catalogue, A seller's catalogue opens.

Built from platform `security/actors.md` (a product's use case without an account has no product check from the machinery), `command/dispatcher.md` (`Admission`), cellar `use-cases/get-seller.md`.

Today `Admission` refuses such a query with `PRODUCT_OFF`; this does for a product's public queries what LUME-161 did for jobs.

The class diagram it carries:

```mermaid
classDiagram
  class Admission {
    +admit(permission, input)
  }
  class ForAccount {
    <<interface>>
    +AccountId account
  }
  class ProductGate {
    <<interface>>
    +hasProduct(account, product) Boolean
  }
  Admission ..> PermissionGate : allows(actor, account or none, permission)
  Admission ..> ProductGate : only when the input is ForAccount
  Admission ..> ForAccount : reads the account
```

The sequence diagram it carries:

```mermaid
sequenceDiagram
  autonumber
  participant D as Dispatcher
  participant A as Admission
  participant G as PermissionGate
  participant P as ProductGate
  participant UC as the use case
  D->>A: admit(permission, input)
  A->>G: allows(actor, the input's account or none, permission)
  alt the input is ForAccount and the permission is a product's
    A->>P: hasProduct(account, product)
    P-->>A: off: 403 PRODUCT_OFF
  else no account
    A-->>D: admitted, no product check
  end
  D->>UC: execute(input), which checks the product itself
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A query of a product's permission whose input names no account reaches its use case, which checks the product itself
- [x] #2 A product's command or query that names an account is still refused with `PRODUCT_OFF` when the product is off
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `Admission.admit` checks the product only when the input is `ForAccount`: a product's command or query that names no account (Cellar's public queries, which name an address) skips the product check, and its use case makes it itself, as `platform/security/actors.md` and `platform/command/dispatcher.md` already say. A job's call still skips it as before; one that names an account is still refused with `product.off`.
- Test fixtures: a `TestPublicProductQuery` (not `ForAccount`) with its use case under a Cellar permission, `TestPermissions.WINES_READ`; listed in `platform/testing/testing.md`'s `TestUseCases`.
- `DispatcherTest`: the anonymous actor's public product query runs with no product on; the existing product-off tests keep covering the account case, with a `TestProductQuery` (`ForAccount`) beside the command.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `dispatcher.md` and `actors.md` already described this behaviour, so no doc beyond the testing fixture list changes.
- Review: removed `dispatcher.md`'s sentence about this change (it described history, and claimed `DispatcherTest` covered both); added the account-named product query test; flattened `Admission`'s product check.
- Rebased onto `cellar/shared-catalogue` after LUME-229 merged into it; no conflicts.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/98
<!-- SECTION:FINAL_SUMMARY:END -->
