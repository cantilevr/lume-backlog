---
id: LUME-169
title: Landing refuses a branch whose release is older than its code
status: To Do
assignee: []
created_date: '2026-12-08T20:35:39Z'
labels: []
dependencies:
  - LUME-165
  - LUME-166
  - LUME-167
  - LUME-168
type: chore
project: lume-backlog
ordinal: 144000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The "land milestone" workflow (`scripts/land-milestone.sh`) fast-forwards each repo's `main` to an integration branch without checking that the branch's head was released. After a rebase onto `main` it was not: its latest release was built from the code before the rebase, and landing would deploy that image. On 2026-12-08 `chore/parallel-tests` in lume-api was rebased after `chore/jobs-off-in-tests` landed, and its recorded release (2.0.1) lacked LUME-115's code until a later pull request rebuilt it (2.0.2). A release tags the commit it builds, so a head with no release tag has not been released.

In each repo with a release workflow, landing checks that the integration branch's head carries a release tag, and refuses otherwise, before moving any `main`. doc-6 says, where it says the branch rebases, that its versions are rebuilt by running each repo's release workflow by hand on the branch (LUME-165 to LUME-168), and the landing skill says what to do when landing refuses for this.

Built from: lume-backlog scripts/land-milestone.sh, .github/workflows/land-milestone.yml; doc-6, Tasks with no milestone; plugin/skills/landing/SKILL.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Landing refuses, naming the repo and the branch, an integration branch whose head in a repo with a release workflow has no release tag, and moves no main
- [ ] #2 doc-6 and the landing skill say how to rebuild a rebased branch's versions before landing it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
