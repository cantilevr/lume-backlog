---
id: LUME-12
title: Argo CD
status: To Do
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-27T10:16:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-10
type: chore
project: lume-infra
ordinal: 12000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-infra docs/README.md (Layout, One-time steps)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `.sops.yaml` holds the age public key; `bootstrap/` holds Argo CD with ksops, the root application, the repository credential `lume-infra-repo` from lume-bot's App, and the command that makes the Secret `sops-age` from your copy of the age key, which is never committed; you apply it once (One-time steps 5)
- [ ] #2 The root application manages itself and every application in `apps/`, following `main`
- [ ] #3 A change merged there is applied without anyone running a command, and a SOPS-encrypted Secret reaches the cluster decrypted
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
