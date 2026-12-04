---
id: LUME-63
title: Access
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-04T15:49:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-64
type: feature
project: lume-console
ordinal: 63000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-console docs/patterns/access.md, errors.md, conventions.md "Rules lint enforces"; the client's `ownPermissions` (LUME-87); designs #toast-access, #no-access

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.

Permissions held outside any account come from the client's `ownPermissions` (LUME-87). `hasModule` waits for Cellar, with product-off (agreed).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Permissions reach the screen only through platform/access, from GET /accounts/{accountId}
- [x] #2 Actions go through useAction, whose permission takes only a value from permissionOf, and lint refuses anything else
- [x] #3 A 403 access.denied on a call reloads the account and checks the route again, with #toast-access; a page you may not open shows #no-access. Product-off (#product-off) waits for the first product module, Cellar
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/patterns/access.md`, `errors.md`, `data.md`, `forms.md`; designs [no-access](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#no-access), [toast-access](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#toast-access).

```mermaid
flowchart LR
  subgraph access["platform/access"]
    held["isHeld: ownPermissions or the account's permissions"]
    useAccess --> held
    Can --> useAccess
    needs["needs: a route's beforeLoad, throws NoAccess"] --> held
    useAction["useAction: run, permission, pending, error"]
    NoAccessPage
  end
  PageError["platform/errors PageError: the router's defaultErrorComponent"] -- NoAccess --> NoAccessPage
  qc["query client onError"] -- "403 access.denied / product.off" --> reload["platform/api access-changed: reload every account"]
  reload --> accessChanged["app/router accessChanged: router.invalidate + toast"]
```

- `useAccess().can`, `<Can action>`, `needs` all read through `isHeld`: the client's `ownPermissions` (LUME-87) or the route's account's `permissions` (agreed: option A). `hasModule` waits for Cellar (agreed).
- `useAction` in `platform/access/use-action.ts`; lint lets only that folder call `mutate`/`mutateAsync`, and refuses a `permission` in `useAction({...})` that isn't `permissionOf.<x>` written in the call (agreed). The identity actions (sign in, request a link) move onto it.
- No access (agreed): `needs` throws `NoAccess`; the router's `defaultErrorComponent`, `PageError`, shows `NoAccessPage` and rethrows anything else; LUME-65 adds page-failed and page-bug and puts it in the shell.
- A 403 (agreed): `makeQueryClient({ onSessionEnded, onAccessChanged })`; `access-changed.ts` refetches every account in the cache, then `accessChanged` invalidates the router and shows the toast with the fixed id `access-changed`. Sonner's `<Toaster>` in `__root`, bottom-right, plain `toast()`.
- The toast's text is `platform`'s own `accessChanged` (agreed), apart from `access.denied`'s sentence.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: No access shows under the account route without the shell until LUME-65. No route needs a permission yet (LUME-72's details is the first), so its tests draw a page in a small route tree written in the test, `test/platform/access/in-account.tsx`, with a `main` standing in for the shell's.
- The handler leaves a 403 on the account's own load alone: that's the account route's "No access to this account", and refetching it again would loop.
- `loadAccount` refetches an account whose last load failed, rather than `ensureQueryData` answering the cached failure, so after a 403 elsewhere the account route sees what the account says now, and shows "No access to this account" when it refuses you.
- `useLumeForm` shows no alert on a 403 `access.denied` or `product.off`: the toast says it (`forms.md`).
- Sonner's toaster reads `matchMedia`, which jsdom lacks: `test/setup-jsdom.ts` gives it one.
- Lint rules checked by hand, with files dropped in and removed: in a feature, `m.mutateAsync()` is refused; `useAction(o)`, `useAction({ ...o })` and `permission: "account:details:change"` are all refused; `permissionOf.signIn` passes.
- After a fresh-context review:
  - A loader whose call kept answering 403 would have looped: reload, invalidate, 403 again. The handler now compares the accounts before and after reloading, and the route checks again only when one answered differently or now refuses you; the toast shows either way. Unit tests cover all three.
  - `PageError` rethrew anything that wasn't `NoAccess`, and the root has no error page of its own, so a page's bug unmounted the app. It now shows the router's own error, as before this PR, until LUME-65 brings page-failed and page-bug.
  - Lint holes closed, checked by hand the same way: `const { mutateAsync } = m`, `m["mutateAsync"]`, and `import { useAction as act }` are refused.
  - The handler finds the account's queries by `meta: { isAccount: true }` on `accountQuery`, not by matching their key, which a future `/accounts/<something>` key would also have matched.
  - New tests: a page turning into No access when a 403 elsewhere takes its permission away; the account now refusing you, with a 403 as well as a 404; a deep link to a page needing a permission in an account that refuses you shows the account's own failure, not No access. That last one already held; the test keeps it.
  - Stale docs fixed: `data.md` (the account's own failure is "No access to this account", without the shell; every account reloads at once, not "marked stale"), `errors.md` (a 403 on another call shows the toast, not `product.off`'s sentence), `conventions.md` (how the `useAction` rule is enforced).
  - Left as is: a `useQuery` that keeps answering 403 reloads the accounts and shows the toast again on each window focus. No query does that today, and the toast's fixed id keeps it to one at a time.
- Docs updated in this pull request: `access.md` (how it's built, the 403 flow), `features.md`, `forms.md`, `testing.md`, `data.md`, `errors.md`, `conventions.md`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/11
<!-- SECTION:FINAL_SUMMARY:END -->
