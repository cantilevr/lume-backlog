---
id: LUME-368
title: Argo CD's UI, only for you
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
Argo CD has no address outside the cluster: seeing what it synced, an app's health, or why a sync failed means `kubectl port-forward` with the cluster's credentials. Its server already runs without TLS (`server.insecure: true`), and Dex and notifications are off. The tunnel serves `api.lumeserve.com` and `cellar.lumeserve.com`, and Cloudflare Access is not used yet.

How it works:
- The UI is at `argocd.lumeserve.com`, through the tunnel.
- Cloudflare Access stands in front and lets in only your email. Behind it, Argo CD's own admin login; Dex stays off.
- You may refresh and sync from it, which helps when a sync has used up its retries. Everything still syncs from `main`, so a change made in the UI is undone by the next sync.
- Only the UI: the `argocd` CLI doesn't reach it from outside the cluster.

Integration branch: chore/argo-cd-ui

Docs to update: lume-infra `docs/README.md`, Argo CD and the tunnel's hostnames; the Workspace document (doc-11) if it lists where to look at production.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Argo CD's UI opens at its hostname for you, after you sign in
- [ ] #2 Anyone else is stopped at the edge and never reaches Argo CD
- [ ] #3 The UI shows every application with its synced revision and its health
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
