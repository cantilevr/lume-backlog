---
id: DRAFT-2
title: 'A wine: the removal dialog only waits 300 ms for Wines'
status: Draft
assignee: []
created_date: '2026-12-11T16:56:59Z'
labels:
  - console
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
LUME-148 meant the Remove dialog to stay open, with its spinner, until Wines opens (`wine.md`, "Removing, waiting"; commit "the removal dialog waits until Wines opens"). In practice, once the removal answers, `useRemoveWine` starts moving to Wines. After the router's `pendingMs` (300 ms), Wines' pending state hides the wine page, and the dialog with it, while Wines' lists are still loading.

The page test "holds the dialog open, with a spinner, until the removal and the reloaded lists answer" (`test/features/cellar/pages/wine-page.test.tsx`) is flaky because of this. Its spinner shows on the same 300 ms timer, so whether the test sees it is a race. It fails about 1 run in 20, and always on `cellar/catalogue` once a 400 ms pause is added before its checks.

Found during LUME-150 (2026-12-11). How long the dialog should stay up (until the removal answers, or until Wines has loaded) is the user's to decide. The test then follows that decision without racing the router's timers.

Project: lume-console.
<!-- SECTION:DESCRIPTION:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
