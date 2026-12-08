---
id: LUME-108
title: >-
  lume-console's Renovate opens a pull request for each new version of our own
  packages
status: To Do
assignee: []
created_date: '2026-11-27T00:40:00Z'
updated_date: '2026-12-08T15:12:15Z'
labels:
  - console
dependencies:
  - LUME-105
type: chore
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
doc-7 wants a pull request of its own in each app for every new version of our own packages. They are private GitHub Packages, so Renovate needs a token to read them in this repo, and a rule that keeps them out of the weekly group of minor and patch updates. Renovate watches main, which Foundation: Sign-in has reached. Renovate's pull request installs the new version straight after it is published, so this repo exempts our packages from pnpm's release-age wait first.

Built from: lume-console renovate.json; doc-7 (lume-tokens and lume-api-client)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A new lume-api-client or lume-tokens version opens its own Renovate pull request in lume-console, outside the weekly group
- [ ] #2 Renovate's dependency dashboard in lume-console shows no lookup failure for an @cantilevr package
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
