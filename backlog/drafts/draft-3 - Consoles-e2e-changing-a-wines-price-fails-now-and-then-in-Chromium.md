---
id: DRAFT-3
title: 'Console''s e2e: changing a wine''s price fails now and then in Chromium'
status: Draft
assignee: []
created_date: '2026-12-11T16:56:59Z'
labels:
  - console
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The end-to-end test "opens a wine by its address, changes its price, and finds it changed after a reload" (`e2e/cellar.spec.ts`) sometimes fails in Chromium only: after Save shows "Saved" and the page reloads, Price reads 12.50 instead of 14.00. It failed on LUME-188's CI run (2026-12-11, run 48810296273) and on LUME-150's first run (run 48828739816), and passed when run again. WebKit has passed every time.

Found during LUME-150 (2026-12-11). The cause hasn't been looked into. Possibilities: "Saved" matching before the save the test means, the reload racing the save, or the price field taking the typed value late in Chromium.

Project: lume-console (`e2e/`).
<!-- SECTION:DESCRIPTION:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
