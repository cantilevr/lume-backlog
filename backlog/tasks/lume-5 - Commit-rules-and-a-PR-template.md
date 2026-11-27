---
id: LUME-5
title: Commit rules and a PR template
status: In Progress
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-27T04:10:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-4
type: chore
project: lume-designs
ordinal: 5000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 commitlint in the commit-msg hook and CI; a PR template with "Plan", "Implementation notes" and "Docs to update"; Renovate's weekly group, with `LUME-0:` commits, passing `renovate-config-validator`; task status through LUME-4
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
The same setup as `lume-backlog` (LUME-2, LUME-4), copied:

1. `.github/workflows/report-task-status.yml`, calling `lume-backlog`'s `send-task-status.yml@main`. It comes first, so this PR's own opening reports `started`.
2. commitlint: `commitlint.config.mjs` (the shared copy), `.githooks/commit-msg`, and `.github/workflows/commitlint.yml` on the PR's commits and title.
3. `.github/pull_request_template.md` with "Plan", "Implementation notes", "Acceptance criteria" and "Docs to update".
4. `renovate.json` (weekly minor and patch group, `LUME-0:` prefix, the regex manager for pinned `--package` versions) and `.github/workflows/renovate-config.yml` running `renovate-config-validator --strict`.
5. The README gets a Setup line: `git config core.hooksPath .githooks`, which needs Node.
<!-- SECTION:PLAN:END -->
