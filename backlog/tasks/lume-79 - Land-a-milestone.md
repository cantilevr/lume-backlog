---
id: LUME-79
title: Land a milestone
status: Done
assignee: []
created_date: '2026-11-27T01:14:00Z'
updated_date: '2026-12-07T12:35:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-78
type: chore
project: lume-backlog
ordinal: 79000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 7: Landing.

Built from: doc-6 From task to production, Until staging exists; plugin/skills/landing/SKILL.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The workflow fast-forwards the main of every repo with the milestone's integration branch, except lume-backlog, to its integration branch, as lume-bot; a repo already fast-forwarded is skipped, and it stops naming the repo when a fast-forward fails
- [x] #2 A dry run lists what it would do without changing anything
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Fix the land milestone workflow merged in #9. GitHub could not parse it, so it never registered as a workflow and could not be dispatched: "Workflow does not have 'workflow_dispatch' trigger".
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
The `milestone` input's description was a plain YAML value containing `: ` (`"Foundation: Sign-in"`), which YAML reads as a mapping. Every push run since the merge failed with "This run likely failed because of a workflow file issue". The value is now quoted. actionlint reports the old file (`6:63: could not parse as YAML: mapping values are not allowed in this context`) and passes on every workflow in this repo.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-backlog/pull/10
<!-- SECTION:FINAL_SUMMARY:END -->
