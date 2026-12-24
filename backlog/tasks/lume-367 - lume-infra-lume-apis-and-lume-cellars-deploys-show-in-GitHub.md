---
id: LUME-367
title: 'lume-infra: lume-api''s and lume-cellar''s deploys show in GitHub'
status: To Do
assignee: []
created_date: '2026-12-21T03:10:36Z'
updated_date: '2026-12-24T01:52:08Z'
labels: []
dependencies: []
type: chore
project: lume-infra
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A release of lume-api or lume-cellar records its version in lume-infra (`scripts/record-version.sh`), and Argo CD syncs it to the cluster. Nothing in GitHub says which version runs in production, when it got there, or that a sync failed: that is only visible in the cluster (see LUME-368). GitHub Deployments, in an environment `production`, show it on the repo's page, its commits and its pull requests.

How it works:
- The deployment is in the code repo whose version it is: lume-api or lume-cellar.
- lume-api and lume-cellar: Argo CD's notifications create it and set its state, as lume-bot, which needs the deployments permission. A release workflow can't: it ends when the version is recorded on lume-infra's integration branch, and production moves only when that branch lands on `main`.
- Argo CD's applications deploy from lume-infra, so the notification names the code repo (`repoURLPath`) and the version's tag, `v<version>` (`revisionPath`), instead. It takes any repo lume-bot is installed on. It finds the deployment by that tag and the environment, so each later state updates the same deployment; leave `reference` out, so that it is created and found by the same tag.
- The version comes from the image in the sync's own result (`app.status.operationState.syncResult.resources[].images`), which is the one being deployed. `app.status.summary.images` is what already runs, so it is the old one while a sync is in progress. `GetAppDetails` can't be used: it doesn't read values from an application's second source.
- A chart that doesn't render never starts a sync, so it makes no deployment: GitHub goes on showing the version that runs.
- All of this is read from the code of Argo CD 3.6.3, the version deployed on 2026-12-24, not tried on the cluster.

LUME-374 and LUME-375 do the same for lume-console and lume-site, which Cloudflare Pages deploys.

Integration branch: chore/deploys-in-github

Docs to update: lume-infra `docs/README.md`, how a version reaches production.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 lume-api and lume-cellar each show a production environment in GitHub with the version running in it
- [ ] #2 A deploy of lume-api or lume-cellar shows in progress once its version is on lume-infra's main and Argo CD starts syncing it, succeeded once it is synced and healthy, and failed when the sync fails or it does not become healthy
- [ ] #3 Each deployment links to the release it deploys
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
