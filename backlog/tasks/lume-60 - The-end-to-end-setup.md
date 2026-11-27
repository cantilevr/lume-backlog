---
id: LUME-60
title: The end-to-end setup
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-59
type: chore
project: lume-console
ordinal: 60000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-console docs/patterns/testing.md; lume-api docs/configuration.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `e2e/compose.yaml` runs, with MinIO's `lume-files` bucket and its CORS rule for the test's address, lume-api's image at the highest version tag in GHCR with Postgres, MinIO and Mailpit, with `e2e/postgres-init.sql` and the settings in patterns/testing.md (the SMTP sender, `lume.web.sign-in-url` at the test's Console address, MinIO, the test admin key, `lume.web.allowed-origin` at the test's address, no cookie domain), locally and in CI
- [ ] #2 A test seeds an owner with lume-cli's invite against it and reads the link from Mailpit
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
