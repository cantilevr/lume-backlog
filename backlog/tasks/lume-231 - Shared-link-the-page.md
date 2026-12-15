---
id: LUME-231
title: 'Shared link: the page'
status: To Do
assignee: []
created_date: '2026-12-15T00:44:29Z'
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
