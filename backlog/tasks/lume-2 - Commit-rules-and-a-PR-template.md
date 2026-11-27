---
id: LUME-2
title: Commit rules and a PR template
status: To Do
assignee: []
created_date: '2026-11-27T01:11:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-1
type: chore
project: lume-backlog
ordinal: 2000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: doc-7 Commits, Dependencies
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 commitlint, in a commit-msg hook in `.githooks/` and in CI on commits and PR titles, refuses anything but `LUME-<n>: <what it does>` with no body
- [ ] #2 The repo has a PR template with "Docs to update"
- [ ] #3 Renovate's config groups minor and patch updates into one weekly PR, with `LUME-0:` commits, and passes `renovate-config-validator`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
