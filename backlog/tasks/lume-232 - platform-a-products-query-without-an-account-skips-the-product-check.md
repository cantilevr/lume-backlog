---
id: LUME-232
title: 'platform: a product''s query without an account skips the product check'
status: To Do
assignee: []
created_date: '2026-12-15T00:44:32Z'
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
- [ ] #1 A query of a product's permission whose input names no account reaches its use case, which checks the product itself
- [ ] #2 A product's command or query that names an account is still refused with `PRODUCT_OFF` when the product is off
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
