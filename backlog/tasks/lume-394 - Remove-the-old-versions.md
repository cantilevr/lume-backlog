---
id: LUME-394
title: Remove the old versions
status: To Do
assignee: []
created_date: '2026-12-26T14:56:34Z'
labels:
  - lume-backlog
dependencies:
  - LUME-393
type: chore
ordinal: 315000
workflow_history:
  - at: '2026-12-26T14:56:34Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Starts once `chore/commit-hash-versions` has landed and a later landing has put a second commit-named build of both lume-api and lume-cellar in production, so there is one to go back to; LUME-378 and LUME-379 provide it. It has no pull request: its status is moved by hand.

First list everything below as it is that day, and delete only what the user approves from that list.
- Every GitHub release, and every `v*` tag except `v0.0.*`, in the six code repos (317 of each on 2026-12-26).
- Every version of the four npm packages above 0.0.x.
- Every lume-api and lume-cellar image with an x.y.z tag, its SHA tag with it. Then an untagged one only if no kept image's manifest list names it. Never one tagged only with a commit, or with a commit and `latest`, nor one that lume-infra's `main` records, now or in the commit before, whatever its tags.
- The labels major, minor, patch, no-release and breaking-change.

Needs a login with `read:packages` and `delete:packages`. Releases and tags can't be restored; packages and images can, for 30 days. Links to old releases stop working, and commits from before the switch no longer install, so going back is by image, never by rebuilding old code. A public package's version with over 5,000 downloads needs GitHub Support.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 No release, tag, package version, image or label from the old convention is left
- [ ] #2 Every repo's main installs and builds from a clean checkout
- [ ] #3 Every image kept still pulls for arm64
- [ ] #4 Production runs throughout
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
