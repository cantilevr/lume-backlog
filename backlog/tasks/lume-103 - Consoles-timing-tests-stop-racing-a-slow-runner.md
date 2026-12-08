---
id: LUME-103
title: Console's timing tests stop racing a slow runner
status: To Do
assignee: []
created_date: '2026-12-08T14:12:55Z'
updated_date: '2026-12-08T14:16:07Z'
labels:
  - console
milestone: m-0
dependencies: []
priority: low
type: bug
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Some of Console's tests race real time, which a longer wait can't fix (found reviewing LUME-102): _signedIn.test.tsx sleeps 200 ms then expects no spinner, and finds the spinner, sleeps 250 ms and expects it still there; choose-account-page.test.tsx expects the skeleton while the accounts are delayed 1 second. A slow enough runner fails each. They're rewritten to check what happened and when, rather than what is there after a sleep.

Built from: lume-console test/app/routes/_signedIn.test.tsx, test/features/account/pages/choose-account-page.test.tsx; docs/patterns/testing.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The blank page is checked by when the spinner first shows, at 300 ms or later, so a slow runner can't fail it
- [ ] #2 The spinner's 500 ms minimum is checked by when it shows and when it goes, so a slow runner can't fail it
- [ ] #3 The accounts' skeleton is checked while the accounts are held back until the test has seen it
- [ ] #4 The whole unit suite passes
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
