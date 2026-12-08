---
id: LUME-173
title: >-
  A lume-cli rebuild compares the admin client with the branch's own last
  release
status: To Do
assignee: []
created_date: '2026-12-08T21:56:58Z'
labels:
  - cli
dependencies: []
priority: low
type: bug
project: lume-cli
ordinal: 148000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
LUME-166's manual rebuild computes the admin client's bump by comparing the branch's admin client with the repo's latest release. The latest release can come from another integration branch: on 2026-12-08 it was v1.0.0 from foundation/sign-in (admin client 2.0.3), so a rebuild of chore/products-tests-catch-sends, on main with admin client 1.6.0 (last released as v0.4.4), read as a downgrade and refused as major. A rebuild compares instead with the release on the branch's own history: the nearest `v*` tag reachable from its head.

Built from: lume-cli .github/workflows/release.yml, docs/conventions.md; lume-backlog doc-6, Versions, Rebuilds

Integration branch: bug/rebuild-compare
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A rebuild of an integration branch computes the admin client's bump against the release on that branch's own history, not a release made from another integration branch
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
