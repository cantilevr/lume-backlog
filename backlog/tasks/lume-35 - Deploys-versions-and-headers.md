---
id: LUME-35
title: Deploys, versions and headers
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-33
  - LUME-34
type: chore
project: lume-console
ordinal: 35000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-console docs/conventions.md Deploys, Security headers; doc-6 Versions
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A merge into the integration branch gets a version, 0.1.0 first and then a patch each time, tagged, and is served at app.lumeserve.com; a push to main never releases
- [ ] #2 `_headers` sends the Content-Security-Policy, Referrer-Policy, X-Content-Type-Options and Permissions-Policy in docs/conventions.md, with production's addresses, UPLOAD_ORIGIN and FILES_ORIGIN
- [ ] #3 A thrown error reaches Sentry with the environment and the commit as release
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
