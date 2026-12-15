---
id: LUME-231
title: 'Shared link: the page'
status: In Progress
assignee: []
created_date: '2026-12-15T00:44:29Z'
updated_date: '2026-12-15T16:07:00Z'
labels:
  - console
milestone: m-3
dependencies:
  - LUME-230
type: feature
project: lume-console
ordinal: 189000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Shared catalogue, The seller chooses the address.

Built from lume-console `pages/shared-link.md` (the address field, the dialog, the refusals), `patterns/forms.md`. Designs: `#shared-link`, `#shared-link-none`, `#shared-link-changing`, `#shared-link-taken`, `#shared-link-saving`, `#shared-link-read-only`.

Bumps the client to the version with "account: claim the address".

This task closes the slice. Check, in production: an owner claims an address.

Docs to update: doc-8, capability 16: Settings > Shared link.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Settings shows "Shared link" after Details: the address after the fixed prefix, lowercased as typed, checked by the request's schema before sending
- [ ] #2 A first address saves at once; changing a set one asks "Change the shared link?" first; a refusal shows under the field
- [ ] #3 Without `account:address:claim`, the address shows as a value, or "Not set"
- [ ] #4 An end-to-end test claims an address and sees it after a reload
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `docs/pages/shared-link.md`, `patterns/forms.md`, `patterns/shell.md`, `patterns/routing.md`, and the designs `#shared-link`, `#shared-link-none`, `#shared-link-changing`, `#shared-link-taken`, `#shared-link-saving`, `#shared-link-read-only`.

- Bump `@cantilevr/lume-api-client` to 4.11.0, which has `claimAddress` and the account's `address`.
- `features/account/api/use-claim-address.ts`: `useClaimAddress`, `useAction` over the client's mutation with `permissionOf.claimAddress`; the answer, the account, replaces it in the cache, then the router is invalidated. `claimAddressSchema` is the client's `ClaimAddressBody`.
- `features/account/components/address-field.tsx`: `AddressField`, a text field on `FieldFrame` and `ui/`'s `InputGroup`, with `cellar.lumeserve.com/` as a fixed prefix that also describes it, lowercasing what's typed.
- `features/account/pages/shared-link-page.tsx`: `SharedLinkPage`. With `account:address:claim`, a form that edits (`useLumeForm` with `edits`: Discard, "Saved", the leave guard), its hint `addressNone` while there's no address, else `addressHint`. A first address saves at once; changing a set one goes through `LumeForm`'s `onSubmit`: the field is checked first, then `ConfirmDialog` asks "Change the shared link?", naming the old link, and Change awaits `form.submit()`. Without the permission, a `DescriptionList`: the link, or "Not set".
- The route `settings/shared-link`, needing `account:accounts:view`, its title "Shared link · {account} · lume", its place `settings` › `sharedLink`; Settings lists it between Details and Languages.
- Text in `account`'s and `shell`'s locales, in both languages; the three refusal codes read the page doc's sentences.
- Tests: the page's component tests (first save, the dialog and Cancel, a refusal under the field, lowercasing, read-only, Not set) and an end-to-end test that claims an address and sees it after a reload.
- Docs: `languages.md`'s note that Settings lists Languages right after Details goes; the page doc follows anything the build settles.

The product lines under the form (`linkLine`) are LUME-243's, not this task's.
<!-- SECTION:PLAN:END -->
