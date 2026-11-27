---
id: LUME-34
title: Console's Pages project
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-11
  - LUME-14
  - LUME-15
  - LUME-32
type: chore
project: lume-infra
ordinal: 34000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-console docs/conventions.md Deploys; lume-infra docs/README.md (Which branch production follows, Files)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A Cloudflare Pages project in Terraform builds lume-console with `console_production_branch` as its production branch, set to `foundation/sign-in`, served at app.lumeserve.com
- [ ] #2 Its build gets VITE_API_URL=https://api.lumeserve.com, Console's Sentry DSN, UPLOAD_ORIGIN (R2's S3 address, a Terraform output), FILES_ORIGIN=https://files.lumeserve.com, the environment `production`, and a read:packages token
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
