---
id: DRAFT-14
title: Each deploy of lume-api and lume-cellar shows in GitHub
status: Draft
assignee: []
created_date: '2026-12-21T03:10:36Z'
updated_date: '2026-12-21T03:10:36Z'
labels: []
dependencies: []
type: chore
project: lume-infra
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A release of lume-api or lume-cellar records its version in lume-infra (`scripts/record-version.sh`), and Argo CD syncs it to the cluster. Nothing in GitHub says which version runs in production, when it got there, or that a sync failed: that is only visible in the cluster (see the Argo CD UI draft). GitHub Deployments, in an environment `production`, show it on the repo's page, its commits and its pull requests.

Open questions:
- Which repo holds the deployment: the code repo whose version it is (lume-api, lume-cellar), lume-infra, or both?
- What marks it succeeded or failed: Argo CD's notifications (off today, `notifications.enabled: false`, and they would need a GitHub credential, such as lume-bot's), or the release workflow waiting on the sync?
- Are lume-console and lume-site, deployed by Cloudflare Pages, in scope, and does Pages already report its deploys to GitHub?
- Depending on the answers, this splits into a lume-infra task and one per code repo's release workflow.

Not part of Cellar: Agents: to be planned into a milestone, or given an integration branch as a chore (doc-6, Tasks with no milestone).

Docs to update: lume-infra `docs/README.md`, how a version reaches production; each released repo's `docs/conventions.md` if its release workflow changes.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Each repo deployed by Argo CD shows a production environment in GitHub with the version running in it
- [ ] #2 A deploy shows in progress once its version is recorded, succeeded once Argo CD has synced it and it is healthy, and failed when the sync fails or it does not become healthy
- [ ] #3 Each deployment links to the release it deploys
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
