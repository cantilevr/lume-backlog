---
id: LUME-389
title: 'lume-site: deploys are named by their commit'
status: To Do
assignee: []
created_date: '2026-12-26T14:56:32Z'
labels:
  - lume-site
dependencies: []
type: chore
ordinal: 310000
workflow_history:
  - at: '2026-12-26T14:56:32Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
New: `scripts/record-deployment.sh` creates the GitHub deployment on the commit's SHA and links to `https://github.com/cantilevr/lume-site/commit/<sha>`.
Goes away: `version.yml`, `release.yml`, `scripts/version.sh`, `scripts/rebuild-target.sh`; the wait for a release tag.
With the user's approval, already given, Claude removes `version`, and nothing else, from the ruleset's required checks just before this pull request merges, and compares the ruleset before and after.

Integration branch: chore/commit-hash-versions

Docs to update: lume-site `docs/conventions.md`, `docs/patterns/layout.md`.
The pull request's own "Docs to update" says none: LUME-393 changes lume-backlog's documents.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A merge creates no version, tag or release
- [ ] #2 A production deployment in GitHub is on its commit and links to it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
