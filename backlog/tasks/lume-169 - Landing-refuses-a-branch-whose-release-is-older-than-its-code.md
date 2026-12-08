---
id: LUME-169
title: Landing refuses a branch whose release is older than its code
status: In Progress
assignee: []
created_date: '2026-12-08T20:35:39Z'
updated_date: '2026-12-08T21:50:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
`scripts/land-milestone.sh` checks, for every repo whose `main` would fast-forward, that the integration branch's head was released, and refuses before moving any `main` otherwise. The documents say how to rebuild.

1. **The check** (in the loop that already compares each repo's `main` with the branch, only for a repo that is `ahead`):
   - The repo has a release workflow when `.github/workflows/release.yml` exists at the branch's head (contents API, `ref=<head sha>`); otherwise it is not checked (today lume-infra, lume-designs, lume-cellar).
   - The head is released when a `v*` tag points at it: `repos/<repo>/tags` gives each tag's commit, already peeled, so lightweight and annotated tags both count. This is the same test the release workflows use to refuse a rebuild of a released head.
   - Pending open question 1: a head whose own commits since its nearest released ancestor all merged with the `no-release` label is accepted.
   - A refused repo shows in the table as `refuse: <short sha> has no release`, so a dry run lists every one; after the table the run stops naming each repo and the branch, and says to rebuild them (doc-6, Versions, Rebuilds). Nothing moves. Diverged repos keep stopping as they do now.
   - It applies to a milestone and to a task's own branch alike.
2. **doc-6**: "Tasks with no milestone" says the rebased branch's versions are rebuilt by running each repo's release workflow by hand on it (Versions, Rebuilds) before it lands, and that landing refuses a head with no release. "Land and promote" (step 5) says landing checks each head was released.
3. **Landing skill**: section 2 says what to do when landing refuses for this: run `gh workflow run release.yml -R cantilevr/<repo> -f branch=<branch>` for each repo it names (lume-tokens with `-f bump=patch|minor|major`; lume-api and lume-cli with `-f major=true` when the run refuses a computed major the user confirms), wait for it, and land again.
4. **Verify**: run the script locally with dry run `true` against the live repos (read-only): `chore/rebuild-after-rebase` (lume-tokens' head 7ea114e is untagged after LUME-168 merged with `no-release`; the other three are tagged), and a milestone, and paste the summaries here. lume-backlog has no script tests, so none are added.
<!-- SECTION:PLAN:END -->
