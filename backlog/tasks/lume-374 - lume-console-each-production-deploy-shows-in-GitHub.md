---
id: LUME-374
title: 'lume-console: each production deploy shows in GitHub'
status: To Do
assignee: []
created_date: '2026-12-24T01:51:59Z'
labels:
  - console
dependencies: []
type: chore
project: lume-console
ordinal: 295000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Cloudflare Pages builds and deploys lume-console on each push to `main`, and nothing in GitHub says which version runs in production or when it got there. A GitHub deployment, in an environment `production`, shows it on the repo's page, its commits and its pull requests, as LUME-367 does for lume-api and lume-cellar.

How it works:
- Cloudflare Pages goes on building it, and already posts a check, "Cloudflare Pages", on each commit.
- A workflow creates the deployment on a push to `main`, for the release's tag on that commit, and sets its state from that check. It needs no Cloudflare credential.

Integration branch: chore/deploys-in-github

Docs to update: lume-console `docs/conventions.md`, the new workflow.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 lume-console shows a production environment in GitHub with the version running in it
- [ ] #2 A deploy shows in progress from the push to main, then succeeded or failed as Cloudflare Pages' build does
- [ ] #3 Each deployment links to the release it deploys
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
