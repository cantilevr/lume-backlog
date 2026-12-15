---
id: LUME-213
title: lume-cellar at cellar.lumeserve.com
status: To Do
assignee: []
created_date: '2026-12-15T00:43:36Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-212
type: chore
project: lume-infra
ordinal: 171000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Shared catalogue, lume-cellar deploys, empty.

Built from lume-infra's tunnel and alert rules (README, Alerts). The restart alert is at level `email`.

Docs to update: doc-5, Ingress and Edge (`cellar.lumeserve.com`), and the restart alert; lume-infra's Alerts table in this task's own PR.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `https://cellar.lumeserve.com` reaches lume-cellar through the Cloudflare Tunnel
- [ ] #2 A lume-cellar that keeps restarting emails you, at level `email`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
