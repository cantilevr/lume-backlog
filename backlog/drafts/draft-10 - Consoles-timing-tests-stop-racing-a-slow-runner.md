---
id: DRAFT-10
title: Console's timing tests stop racing a slow runner
status: Draft
assignee: []
created_date: '2026-12-08T14:12:55Z'
updated_date: '2026-12-08T14:12:59Z'
labels:
  - console
dependencies: []
type: bug
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Some of Console's tests race real time, which a longer wait can't fix (found reviewing LUME-102): _signedIn.test.tsx sleeps 200 ms then expects no spinner, and finds the spinner, sleeps 250 ms and expects it still there; choose-account-page.test.tsx expects the skeleton while the accounts are delayed 1 second. A slow enough runner fails each. Fake timers with shouldAdvanceTime, or wider gaps, would take the race out.

Built from: lume-console test/app/routes/_signedIn.test.tsx, test/features/account/pages/choose-account-page.test.tsx; docs/patterns/testing.md
<!-- SECTION:DESCRIPTION:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
