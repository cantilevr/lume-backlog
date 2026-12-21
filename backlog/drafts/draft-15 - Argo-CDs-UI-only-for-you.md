---
id: DRAFT-15
title: Argo CD's UI, only for you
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
Argo CD has no address outside the cluster: seeing what it synced, an app's health, or why a sync failed means `kubectl port-forward` with the cluster's credentials. Its server already runs without TLS (`server.insecure: true`), and Dex and notifications are off. The tunnel serves `api.lumeserve.com` and `cellar.lumeserve.com`, and Cloudflare Access is not used yet.

Open questions:
- Which hostname (`argocd.lumeserve.com`, or another)?
- Who may reach it and how: Cloudflare Access in front (by email, or by GitHub) plus Argo CD's own admin login, or Access plus single sign-on through Dex with GitHub so there is no admin password?
- Read only, or may you sync, refresh and roll back from it? Everything syncs from `main`, so a change made in the UI is undone by the next sync.
- Does the `argocd` CLI need to reach it too (Access in front of the API needs a service token or `cloudflared access`)?

Not part of Cellar: Agents: to be planned into a milestone, or given an integration branch as a chore (doc-6, Tasks with no milestone).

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
