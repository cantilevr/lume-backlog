---
id: LUME-231
title: 'Shared link: the page'
status: Done
assignee: []
created_date: '2026-12-15T00:44:29Z'
updated_date: '2026-12-15T18:00:00Z'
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
- [x] #1 Settings shows "Shared link" after Details: the address after the fixed prefix, lowercased as typed, checked by the request's schema before sending
- [x] #2 A first address saves at once; changing a set one asks "Change the shared link?" first; a refusal shows under the field
- [x] #3 Without `account:address:claim`, the address shows as a value, or "Not set"
- [x] #4 An end-to-end test claims an address and sees it after a reload
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `docs/pages/shared-link.md`, `patterns/forms.md`, `patterns/shell.md`, `patterns/routing.md`, and the designs `#shared-link`, `#shared-link-none`, `#shared-link-changing`, `#shared-link-taken`, `#shared-link-saving`, `#shared-link-read-only`.

- Bump `@cantilevr/lume-api-client` to 4.11.0, which has `claimAddress` and the account's `address`.
- `features/account/api/use-claim-address.ts`: `useClaimAddress`, `useAction` over the client's mutation with `permissionOf.claimAddress`; the answer, the account, replaces it in the cache. `claimAddressSchema` is the client's `ClaimAddressBody`.
- `features/account/components/address-field.tsx`: `AddressField`, a text field on `FieldFrame` and `ui/`'s `InputGroup`, with `cellar.lumeserve.com/` as a fixed prefix that also describes it, lowercasing what's typed.
- `features/account/pages/shared-link-page.tsx`: `SharedLinkPage`. With `account:address:claim`, a form that edits (`useLumeForm` with `edits`: Discard, "Saved", the leave guard), its hint `addressNone` while there's no address, else `addressHint`. A first address saves at once; changing a set one goes through `LumeForm`'s `onSubmit`: the field is checked first, then `ConfirmDialog` asks "Change the shared link?", naming the old link, and Change awaits `form.submit()`. Without the permission, a `DescriptionList`: the address, or "Not set".
- The route `settings/shared-link`, needing `account:accounts:view`, its title "Shared link · {account} · lume", its place `settings` › `sharedLink`; Settings lists it between Details and Languages.
- Text in `account`'s and `shell`'s locales, in both languages; the three refusal codes read the page doc's sentences.
- Tests: the page's (first save, the dialog and Cancel, a refusal before sending and one from the API, read-only, Not set, Portuguese), the field's, the hook's, the sidebar's, and an end-to-end test that claims an address and sees it after a reload.
- Docs: `languages.md`'s note that Settings lists Languages right after Details goes; the page doc follows what the build settles.

The product lines under the form (`linkLine`) are LUME-243's, not this task's.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The form edits what's saved, as the page doc's "Saving, saved, couldn't save: as every form" says, so it has Discard, "Saved" and asks before leaving; no design draws Discard on any page, so the designs don't settle it either way. It sends the whole request (`sends: 'whole'`): the request is one field with no version, and a patch of an unchanged form (Enter with nothing changed) would send `{}`, which the API refuses; sent whole, it re-claims the same address, which is harmless.
- The dialog's placeholder is `{{oldLink}}`, not `{{link}}`: `link` is a deprecated i18next option, which lint refuses as an interpolation key. The page doc's text table follows.
- The field is checked before the dialog opens, so an address the schema refuses shows its error and takes focus without asking first. The dialog holds the old link from when it asked, so it doesn't change to the new one while it closes.
- The read-only value is the bare address, `casa-ferreira`, as `#shared-link-read-only` draws it; the links come with LUME-243.
- `anOwner` now holds `account:address:claim`, as `OWNER` does in lume-api, and `anAccount` has `address: null`, as the API opens an account.
- The claim's answer isn't put in the list of your accounts: nothing there shows the address.
- From review: `AddressField` lowercases the input's value itself and puts the caret back, so a capital typed inside the address doesn't send the caret to the end. It's typed to its request, as `LanguagesField` is, reads its own label, and picks its hint from `hasAddress`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/67
<!-- SECTION:FINAL_SUMMARY:END -->
