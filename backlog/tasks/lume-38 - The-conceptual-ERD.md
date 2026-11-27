---
id: LUME-38
title: The conceptual ERD
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-4
type: docs
project: lume-api
ordinal: 38000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-api docs/README.md, modules/account/persistence.md, modules/identity/persistence.md

This task closes the slice. Check, in production: api.lumeserve.com/health answers through Cloudflare; app.lumeserve.com serves Console's empty app; `lume --help` runs from the installed package; from each repo's CI task on (LUME-4, LUME-18, LUME-33, LUME-37, LUME-7, LUME-9, LUME-5), task statuses move by themselves; the tasks before them are moved by hand (doc-6 Task status).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 docs/domain-model.md holds one erDiagram of every entity in account and identity and how they link, matching their persistence docs
- [ ] #2 docs/README.md's table links it, replacing "The other docs are not written yet" for it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
