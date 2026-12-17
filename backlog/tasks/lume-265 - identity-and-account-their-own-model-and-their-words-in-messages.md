---
id: LUME-265
title: 'identity and account: their own model, and their words in messages/'
status: Done
assignee: []
created_date: '2026-12-15T14:39:23Z'
updated_date: '2026-12-17T18:41:00Z'
labels:
  - console
dependencies: []
type: chore
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/feature-models

lume-cellar's features each have a `model/`: lume-cellar's own types for what the feature shows, the contract between `api/` and `components/`, so a component never depends on the API client's types (LUME-208, lume-cellar `docs/patterns/layout.md`). Console's `api/` instead re-exports the client's types under its own names (`export type Account = AccountResponse`, `LanguagesChange = ChangeLanguagesRequest`), and components and pages use them (`account-logo.tsx`, `languages-page.tsx`), so a change to the API's answers reaches every part that draws them.

Console keeps calling `api/`'s hooks from its components and pages, as a client-only app on TanStack Query does (the upload fields run their whole flow through them); the hooks take and return the feature's `model/` types, mapped in `api/`. Each feature's words move from `locales/` to `messages/`, the name lume-cellar gives them.

The first of three: identity and account, with the rename; LUME-266 does cellar, and LUME-267 has lint enforce the boundaries and Console's docs describe them.

Not part of Cellar: Shared catalogue.

Built from lume-console `docs/patterns/features.md`, `docs/patterns/language.md`, `docs/patterns/testing.md` (a hook's test); lume-cellar `docs/patterns/layout.md` and `docs/conventions.md` (Rules lint enforces).

Docs to update: none; Console's own docs change in its pull request.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Every feature's and the shell's words live in `messages/`, and Console shows the same words in both languages
- [x] #2 identity's and account's `api/` hooks take and return their feature's `model/` types, mapped from the client's answers, and so does what account's `index.ts` gives the shell and cellar
- [x] #3 In identity and account, the API client's types appear only in `api/`; components and pages take their types from `model/`
- [x] #4 Every page behaves as before: the page tests and the end-to-end tests pass unchanged, and each hook's test checks what it maps
- [x] #5 Console's docs name `messages/` for a feature's words
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from lume-console `docs/patterns/features.md`, `language.md` and `testing.md`, and lume-cellar `docs/patterns/layout.md` (a feature's `model/` and `messages/`).

**Integration branch.** Into `cellar/shared-catalogue`, at the user's word, not `chore/feature-models` as the task names.

**Words: `locales/` → `messages/`.** `git mv` each feature's and the shell's `locales/` to `messages/`: `features/identity`, `features/account`, `features/cellar` (with `listing/`), and `app/shell`. The files stay `pt.ts` and `en.ts`, so `en.ts` is still type-checked against `pt.ts`. `app/i18n.ts` imports them from their new places. `platform/i18n/locales/` stays, since it's platform's, not a feature's.

**identity's model.** `features/identity/model/me.ts` holds `Me` (`id`, `email`, `name`, `language`), and `model/sign-in-link.ts` holds `SignInLinkRequest`. `Language` comes from `platform/i18n`, as everywhere else. In `api/`, `meQuery()` has `select: meOf`, so `useMe`, `isSignedIn` and the signed-in layout's `queryClient.query` get a `Me`, while the cache keeps the client's answer. `useChangeMyLanguage` reads the saved language through the same mapping.

**account's model.** `features/account/model/account.ts` holds `Account` (`id`, `name`, `address`, `logoUrl`, `whatsapp`, `languages`, `products`, `version`; no `permissions`, which `useAccess` reads from the cache), `Product` (every product the API lists), `AccountDetailsChange`, `LanguagesChange` and `AddressClaim`. `model/logo.ts` holds `LogoUpload`, `LogoType`, `LogoUploadTarget` (`url`, `key`) and `LogoChange`.
- `api/` maps the client's answers with `accountOf`. `useAccount` uses `select: accountOf` over platform/access's `accountQuery`, so the cache, `useAccess` and live updates are unchanged (agreed). `loadAccount`, `useReloadAccount`, `useMyAccounts`/`loadMyAccounts`, and each mutation's `run` (details, languages, logo change, logo removal) return `Account`. `usePrepareLogoUpload` returns `LogoUploadTarget`.
- `Product` is account's own. `accountOf` type-checks only while the client's `AccountProduct` fits it, so a new product fails the build (agreed). `HomeModule.product` becomes `Product`.
- `loadAccount` returns nothing, since no route uses its value. `loadHome` awaits it, then checks modules against the cached answer inside `api/`, since the model has no permissions.
- Components and pages (`account-logo.tsx`, `languages-field.tsx`, `logo-field.tsx`, `details-page.tsx`, `languages-page.tsx`) import their types from `model/`. Forms keep the client's request schemas from `api/`, which type-check against the model's changes.

**Tests.** The page tests and the end-to-end tests stay unchanged. Each hook's test in `test/features/{identity,account}/api/` also checks what the hook returns: the model's fields, without what the client's answer has beyond them (`permissions`). New tests cover `useMe`'s mapping, `useAccount` and `useReloadAccount`.

**Docs.** `features.md`'s tree shows `model/` and `messages/` for a feature, and `language.md` names `messages/`. The full boundaries and lint stay for LUME-267.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `cellar/shared-catalogue` has account code `main` doesn't: Shared link, with `use-claim-address.ts` and `address-field.tsx`. It's mapped the same way, with `AddressClaim` (only `address`; the claim sends no version).
- The client's `AccountProduct` has 14 products, not two, so `Product` lists all 14. The mapping fails the type check if either side changes.
- `loadAccount` returns nothing. When it returned the mapped account through an extra `await`, the home's loader (which called the inner function) rejected one tick before the account route's. TanStack Router then kept only the child's error, and "No access to this account" never showed (`test/platform/api/access-changed.test.tsx`). Both loaders now go through the same `loadAccount`, as before. The router's outcome depends on the order its loaders reject in; that was true before this change too.
- The mutation hooks' tests expect `{ ...answer, permissions: undefined }`, the answer without its permissions. Builders still return only the client's types, as testing.md says.
- Review: four points, all settled. `shownOf` dropped from the builders. features.md now credits both checks on a shared union (`Product`, `LogoType`): a value only the API has fails the mapping; one only the model has fails where it goes back to the API or `platform/`. `useRequestSignInLink` passes the request straight through, as account's hooks do. `meOf` is no longer exported.
- `docs/patterns/features.md` now describes `model/` and the mapping with `select`. The full boundaries and lint stay for LUME-267.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/73
<!-- SECTION:FINAL_SUMMARY:END -->
