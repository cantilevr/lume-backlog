---
id: LUME-100
title: Sign out outside the shell
status: In Review
assignee: []
created_date: '2026-12-07T13:41:13Z'
updated_date: '2026-12-07T14:01:11Z'
labels:
  - console
milestone: m-0
dependencies: []
priority: high
type: bug
project: lume-console
ordinal: 83000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Someone in no account can't sign out: the bar outside the shell shows only lume and your email, and No account has no Sign out, though the designs and Console's docs have both. LUME-64 left them to LUME-65, which added Sign out only to the shell's person menu.

Built from: lume-console docs/pages/choose-account.md, no-account.md; docs/patterns/errors.md (the account pages); designs #choose-account, #no-account, #account-no-access, #account-failed

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.

A gap in Foundation: Sign-in (LUME-65 left it out), so it is in that milestone and lands with it again (doc-6, Urgent fixes).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The bar outside the shell (choosing an account, No account, no access to an account, an account that couldn't load) has a ghost Sign out button with its icon, after your email, as designed, in both languages
- [ ] #2 No account has an outline Sign out button under its text, as designed
- [ ] #3 Signing out from either ends the session, forgets the last account opened, and leads to sign-in, as the person menu's Sign out does; a failure shows the same toast
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
On the urgent-fix branch `fix/sign-out-and-details` (doc-6, Urgent fixes). Agreed in chat:

1. One sign-out flow: `useSignOutAndLeave` in `features/account` (which owns `forgetLastAccount()`): confirm leaving, identity's `useSignOut`, forget the last account, go to `/sign-in`. The bar, No account and the person menu all use it; the person menu's inline flow moves into it.
2. `BarPage` gets an `action` slot after the muted email; `OutsideShellPage` fills it with a ghost Sign out with the `LogOut` icon, so choosing an account, No account, no access and an account that couldn't load all have it.
3. No account: an outline Sign out with the icon, as `PageMessage`'s action.
4. The clicked button shows its spinner after the delay and is disabled; two clicks on No account's two buttons is a skipped edge case (the second 401 already counts as signed out).
5. A failure shows identity's "Couldn't sign you out" toast and stays.
6. Tests: signing out from choosing an account ends the session, forgets the last account and lands on sign-in; No account has both buttons, in both languages; a failure toasts and stays; the person menu's tests keep passing.
7. Docs: choose-account.md and no-account.md (the call and the failure), shell.md (the shared hook), features.md (`BarPage`'s `action`).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `SignOutButton` (`features/account/components`) is the one button, ghost on the bar and outline on No account, with `LogOut` and the delayed spinner; each button has its own `useSignOutAndLeave`.
- `account` gets its own `signOut` text, which `no-account.md` and `choose-account.md` already listed; the shell keeps its own for the person menu.
- In the tests, `GET /identity/me` is refused only after the page has loaded, as the person menu's tests do; otherwise sign-in's check would send you back.
<!-- SECTION:NOTES:END -->
