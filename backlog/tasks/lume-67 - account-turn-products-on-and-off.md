---
id: LUME-67
title: 'account: turn products on and off'
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-04T19:45:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-66
type: feature
project: lume-api
ordinal: 67000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3: Products and the admin list.

Built from: lume-api docs/modules/account/use-cases/turn-product-on.md, turn-product-off.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 PUT and DELETE /admin/accounts/{accountId}/products/{product} turn a product on and off, and repeating either changes nothing
- [x] #2 ProductGate refuses a product's use cases once it's off
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/modules/account/use-cases/turn-product-on.md` and `turn-product-off.md`, with `account/application.md`, `persistence.md` and `web.md`. The domain (`Account.turnOn/turnOff`, `turnedOn/turnedOff`), the repository's product writes, `Products.of`, the permissions and `ProductGate` already exist.

- `TurnProductOn` and `TurnProductOff`, in `application/command/`: `CommandUseCase<Command, Unit>`, permissions `PRODUCTS_TURN_ON` / `PRODUCTS_TURN_OFF`; each `Command(account, product) : Command<Unit>, ForAccount`, with no version.
- `AccountStore.turnOn(@InAccount id, product)` and `turnOff(@InAccount id, product)`: load with `lock` (agreed: persistence.md's rule, not the flows' `find`), refuse a missing account with `NotFound(account.account.not_found)`, change the account, and `update(account, now)` only when it changed. The invite's private `turnOn(id, products, now)` is renamed so the two don't clash.
- `AdminAccountController`: `PUT` and `DELETE /admin/accounts/{accountId}/products/{product}`, 204, mapping the path's product with `Fields` and `Products.of` (field `product`, as `PageRequest` names `limit`), `@Refuses(ACCOUNT_NOT_FOUND, PRODUCT_REQUIRED, PRODUCT_INVALID)`; the path parameter refers to the `account.product` schema.
- `openapi-admin.json` regenerated.
- Tests:
  - `TurnProductOnTest` / `TurnProductOffTest` (use case): turns it on/off, repeating changes nothing and writes no product row, missing account refused, logged as the command.
  - AC #2, end to end with the real gates: an owner's product use case (the test module's `wines:add`, a `cellar` permission) runs while `cellar` is on, is refused with `product.off` once turned off, and runs again once turned back on.
  - `TurnProductWebTest`: 204 for both, repeated 204, 404 for no account, 422 `account.product.invalid` naming the key for `billing` and for a base module, 401 without the admin key.
- Docs: both use cases' flows say `lock` in place of `find`.

```mermaid
classDiagram
  class TurnProductOn {
    <<CommandUseCase>>
    +permission PRODUCTS_TURN_ON
    +execute(Command) Unit
  }
  class TurnProductOff {
    <<CommandUseCase>>
    +permission PRODUCTS_TURN_OFF
    +execute(Command) Unit
  }
  class AccountStore {
    +turnOn(@InAccount id, product)
    +turnOff(@InAccount id, product)
  }
  class AccountRepository {
    +lock(id) Account?
    +update(account, now) Boolean
  }
  AdminAccountController ..> Dispatcher : send
  TurnProductOn --> AccountStore
  TurnProductOff --> AccountStore
  AccountStore --> AccountRepository
```
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: the store loads the account with `lock`, as persistence.md requires of every writer of its products; the use cases' flows said `find`, and now say `lock`.
- These commands name their account, so they're claimed and need an `Idempotency-Key` (the invite doesn't, so its web test never sent one); the web test sends one.
- The invite's private `AccountStore.turnOn(id, products, now)` is now `turnOnAll`, so it doesn't clash with the new `turnOn(id, product)`.
- The path's `{product}` refers to `account.product` in the admin spec, so the client gets the products' keys as a type, as `account.products[i]` already does. Agreed, after review: a whitespace key (`/products/%20`) does reach the endpoint, and `Products.of` refuses it with `account.product.required`, so both endpoints declare it and both use cases' Refusals tables list it. Kept for simplicity over mapping a blank key to `invalid` in the controller.
- After a fresh-context review: the use-case tests are grouped into nested classes, each checks the command it sent is the one logged with its change, and the lock is tested. Two turn-ons of one product at once both succeed with one row (with `find`, the second fails on the unique constraint). A turn-off waits behind a writer holding the account (with `find`, it doesn't wait). Both were checked to fail with `find`. `AccountRows.queuedBehind` counts sessions waiting behind the holder, directly or through another waiter, since with `lock` the second turn-on queues behind the first.
- AC #2 runs with the real gates: identity's `PermissionGate` (the owner holds the test module's `cellar:wines:add` through `DeclaredTestPermissions`) and account's `ProductGate`, not `TestGates`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/40
<!-- SECTION:FINAL_SUMMARY:END -->
