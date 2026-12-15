---
id: LUME-222
title: Security headers
status: To Do
assignee: []
created_date: '2026-12-15T00:44:00Z'
labels:
  - site
milestone: m-3
dependencies:
  - LUME-221
type: chore
project: lume-site
ordinal: 180000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

Built from lume-site `docs/conventions.md` (Headers: the Content-Security-Policy with `build.inlineStylesheets: 'never'`).

Checked with `wrangler pages dev`, and in production once lume-infra's "The site at lumeserve.com" has landed (a land with deliver off).

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every page sends the security headers lume-site's conventions name, its Content-Security-Policy included, and loads with no CSP violation
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
