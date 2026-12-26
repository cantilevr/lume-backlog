---
id: LUME-380
title: 'lume-tokens: every merge publishes the next number'
status: To Do
assignee: []
created_date: '2026-12-26T14:56:29Z'
labels:
  - lume-tokens
dependencies: []
type: chore
ordinal: 301000
workflow_history:
  - at: '2026-12-26T14:56:30Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Versions stop saying what kind of change they hold: nothing reads it, and a label decides it on every pull request.

New:
- A merge into an integration branch publishes the next number and tags its commit. The number is one more than the highest 0.0.x on GitHub Packages, 0.0.1 first; higher old versions are ignored.
- Publish first, with `--tag latest` (0.0.1 is lower than the versions already there), then create the tag `v<version>` through GitHub's API. If tagging fails, a re-run publishes the next number; a skipped number is fine.
- A run releases only when its commit is still the head of its integration branch and has no `v0.0.*` tag. Otherwise it says so, publishes nothing and succeeds. Older `v*` tags don't count as released. The check is made once, just before publishing; a version that was published is always tagged. When two merges come close together, the first may publish nothing: the second's version holds both.
- A rebuild takes only the branch, and keeps refusing anything that isn't an integration branch.

Goes away: `version.yml`; `scripts/version.sh`'s label logic; the `bump` input; GitHub releases; `no-release` in `renovate.json`. The labels themselves are deleted in LUME-394.

Until this branch lands, rebuild with `gh workflow run release.yml --ref chore/commit-hash-versions -f branch=chore/commit-hash-versions`: without `--ref`, GitHub runs `main`'s old workflow. From the first merge of any task on `chore/commit-hash-versions` until that branch lands, no other integration branch releases in any repo. LUME-378 and LUME-379 start after the landing.
With the user's approval, already given, Claude removes `version`, and nothing else, from the ruleset's required checks just before this pull request merges, and compares the ruleset before and after.

Integration branch: chore/commit-hash-versions

Docs to update: lume-tokens `docs/README.md` (Versions, Checks and releases). It keeps "deprecate a token before removing it".
The pull request's own "Docs to update" says none: LUME-393 changes lume-backlog's documents.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A merge publishes the next 0.0.x and tags its commit, with no label on the pull request
- [ ] #2 Installing the package without naming a version gets the newest 0.0.x
- [ ] #3 Re-running an older release publishes nothing
- [ ] #4 A rebuild asks only for the branch
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
