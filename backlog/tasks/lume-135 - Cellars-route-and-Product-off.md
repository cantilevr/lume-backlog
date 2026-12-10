---
id: LUME-135
title: Cellar's route and Product off
status: In Progress
assignee: []
created_date: '2026-12-08T15:25:33Z'
updated_date: '2026-12-10T13:35:00Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-134
type: feature
project: lume-console
ordinal: 110000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `docs/patterns/access.md` (`hasModule`, Product off), `docs/patterns/features.md` (`features/cellar`), `docs/patterns/routing.md` and `docs/patterns/shell.md`. Builds `hasModule`, the `/cellar` layout route, the Product off page, which isn't on `main` yet, and Cellar's sidebar entry.

It's the first Console task to bump the client, to the version with tasks LUME-122 to LUME-134. It adds a sentence for every code row of add-wine.md's and wines.md's Text tables, and wine.md's `cellar.wine.not_found` row, with the `listing` namespace in `features/cellar`, and `languages` in the test builders' `AccountResponse`. `account` imports no product.

Designs: `#product-off`, `#product-off-owner`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 With Cellar on and `cellar:wines:list`, Cellar is in the sidebar. With Cellar on but without `cellar:wines:list`, `/cellar/...` shows "No access", checked by a route test.
- [ ] #2 Every `/cellar/...` address shows "Product off" while Cellar is off, with the owner told how to turn it on.
- [ ] #3 An end-to-end test opens Cellar from the sidebar.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/patterns/access.md` (`hasModule`, Product off), `docs/patterns/features.md` (`features/cellar`), `docs/patterns/routing.md` and `docs/patterns/shell.md`. Designs: [`#product-off`](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#product-off), [`#product-off-owner`](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#product-off-owner).

```mermaid
flowchart TD
  addr["/accounts/$accountId/cellar/..."] --> acct["$accountId: loads the account, its products and permissions"]
  acct --> bl{"/cellar's beforeLoad: needsModule(queryClient, accountId, 'cellar')"}
  bl -- "cellar not in products" --> off["ProductOff: PageError draws ProductOffPage, in the shell"]
  bl -- "on, without cellar:wines:list" --> na["NoAccess: NoAccessPage"]
  bl -- "on, with cellar:wines:list" --> child["the page"]
  nav["ShellNav"] -- "useAccess().hasModule('cellar')" --> entry["Cellar, opening to Wines"]
```

- **The client** goes from 1.8.0 to 2.4.1, with LUME-122 to LUME-134. The test builders' `AccountResponse` (`anAccount`, and `editing-form.tsx`'s `anAnswer`) get `languages`.
- **`platform/access/`**: `hasModule(product, account)`: the product is in `products` and its list permission is held, from a map of each product with a module to that permission (`cellar`: `permissionOf.listWines`), as `platform` already keys each product's name. `useAccess()` gives `hasModule(product)` beside `can`. `needsModule(queryClient, accountId, product)`, for a route's `beforeLoad`, throws `ProductOff` while the product is off, else `NoAccess` without the permission. `ProductOffPage`: `PageMessage` with `PackageX`, "{{product}} isn't on", "{{product}} isn't on for {{account}}.", and to an owner "Contact lume to turn it on."; "Go to home". `PageError` draws it for `ProductOff`, as it does `NoAccessPage`.
- **An owner** is whoever holds `account:details:change`, OWNER's alone today (agreed); revisited when the Team release adds roles. `access.md` says so.
- **`/cellar`**: `app/routes/_signedIn/accounts/$accountId/cellar.tsx`, the layout with `needsModule(..., "cellar")`, its place the section Cellar; and `cellar/index.tsx`, the shell alone for now. LUME-136 makes `/cellar` go to `/cellar/wines` (agreed).
- **The sidebar**: Cellar, with the `Wine` icon, opening to Wines, which links to `/cellar` until LUME-136 points it at `/cellar/wines` (agreed). Drawn only with `hasModule("cellar")`. The top bar's place takes a section `cellar`, named from `platform`'s product names, with no page of its own.
- **`features/cellar/locales/`**: the `cellar` namespace, and `listing`'s, with a sentence for every code row of `add-wine.md`'s and `wines.md`'s Text tables and `wine.md`'s `cellar.wine.not_found`. Gathered in `app/i18n.ts`.
- **Lint**: `account` and `identity` import no product feature (`features/cellar`); described below, not tested.
- **Tests**: `needs.test.ts` for `needsModule`; `use-access.test.tsx` for `hasModule`; `product-off-page.test.tsx` (owner and not, accessibility); a route test, `cellar.test.tsx`: Product off at `/cellar/...` while Cellar is off, "No access" without `cellar:wines:list`; `shell-nav.test.tsx`: Cellar shown with the module and opening `/cellar`, hidden without; an e2e test opening Cellar from the sidebar.
<!-- SECTION:PLAN:END -->
