---
id: LUME-2
title: Commit rules and a PR template
status: Done
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-27T03:16:00Z'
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
- [x] #1 commitlint, in a commit-msg hook in `.githooks/` and in CI on commits and PR titles, refuses anything but `LUME-<n>: <what it does>` with no body
- [x] #2 The repo has a PR template with "Docs to update"
- [x] #3 Renovate's config groups minor and patch updates into one weekly PR, with `LUME-0:` commits, and passes `renovate-config-validator`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
commitlint (config, commit-msg hook, CI on PR commits and title), a PR template with Docs to update, and renovate.json grouping minor and patch updates weekly with LUME-0: commits, validated in CI. Verified by hand and in PR #1; Docs to update listed there.
<!-- SECTION:FINAL_SUMMARY:END -->
