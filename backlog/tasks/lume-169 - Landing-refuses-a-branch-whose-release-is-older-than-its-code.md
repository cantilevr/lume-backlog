---
id: LUME-169
title: Landing refuses a branch whose release is older than its code
status: Done
assignee: []
created_date: '2026-12-08T20:35:39Z'
updated_date: '2026-12-08T22:27:00Z'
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
- [x] #1 Landing refuses, naming the repo and the branch, an integration branch whose head in a repo with a release workflow has no release tag, and moves no main
- [x] #2 doc-6 and the landing skill say how to rebuild a rebased branch's versions before landing it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
`scripts/land-milestone.sh` checks, for every repo whose `main` would fast-forward, that the integration branch's head was released, and refuses before moving any `main` otherwise. The documents say how to rebuild.

1. **The check**, in the loop that compares each repo's `main` with the branch, only for a repo that is `ahead`:
   - The repo is checked when `.github/workflows/release.yml` exists at the branch's head (contents API, `ref=<head sha>`); a 404 means no release workflow, any other error stops the run.
   - The head is released when a `v*` tag points at it (`repos/<repo>/tags` gives each tag's commit already peeled, so lightweight and annotated tags count), or when every commit from the head back to its nearest `v*`-tagged ancestor is the merge commit of a merged pull request labelled `no-release` (`repos/<repo>/commits/<sha>/pulls`).
   - A refused repo shows in the table as `refuse: <short sha> has no release`; after the table the run stops naming every refused repo and the branch, in a dry run too. Nothing moves.
   - It applies to a milestone and to a task's own branch alike.
2. **doc-6**: "Tasks with no milestone" says a rebase leaves the latest release built from the old code, that the versions are rebuilt by running each repo's release workflow by hand (Versions, Rebuilds), and what landing refuses. "From task to production" step 5 says it refuses an unreleased head.
3. **Landing skill**, section 2: what the refusal looks like and the rebuild command, with lume-tokens' `bump` and lume-api's and lume-cli's `major`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Agreed with the user (they were open questions on the draft):

1. A head whose own commits made no release is accepted when every commit back to its nearest `v*`-tagged ancestor is the merge commit of a pull request labelled `no-release`. A rebased commit belongs to no pull request, so a rebased branch is still refused.
2. A repo is checked when it has `.github/workflows/release.yml` at the branch's head, not from a fixed list, so lume-cellar is checked once it has one.
3. A release tag is a `v*` tag, lightweight or annotated, on the exact head SHA, as the release workflows' own refusal of a released head.
4. Milestones are checked as task branches are.
5. Every unreleased repo is listed in the table, and the run stops after it, dry runs included.

Found while building:

- A failed API call while reading a repo's tags, commits or their pull requests stops the run as an API failure, rather than reporting the repo unreleased (verified with a `gh` wrapper failing the tags call).
- The walk back to the nearest tagged ancestor reads one page of 100 commits; a head with no tagged ancestor within it is refused.
- `chore/rebuild-after-rebase` landed while this was built, so the rebuild command in the skill needs no `--ref`.
- lume-backlog has no tests for its scripts, so none were added; the check was verified with dry runs against the live repos (below).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-backlog/pull/21
<!-- SECTION:FINAL_SUMMARY:END -->
