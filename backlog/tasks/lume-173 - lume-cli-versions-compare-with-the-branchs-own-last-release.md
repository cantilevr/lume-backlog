---
id: LUME-173
title: lume-cli versions compare with the branch's own last release
status: Done
assignee: []
created_date: '2026-12-08T21:56:58Z'
updated_date: '2026-12-08T22:28:00Z'
labels:
  - cli
dependencies: []
priority: low
type: bug
project: lume-cli
ordinal: 148000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
lume-cli's version step compares the admin client and the command manifest with the repo's latest release. The latest release can come from another integration branch: on 2026-12-08 it was v1.0.0 from foundation/sign-in (admin client 2.0.3), so a rebuild of chore/products-tests-catch-sends, on main with admin client 1.6.0 (last released as v0.4.4), read as a downgrade and refused as major, and a merge into any main-based branch would release a major without asking. Both a merge and a rebuild compare instead with the release on the branch's own history: the nearest `v*` tag reachable from the commit being released. The version number is still one bump above the repo's latest release.

Built from: lume-cli .github/workflows/release.yml, .github/workflows/version.yml, .github/actions/version; docs/conventions.md; lume-backlog doc-6, Versions

Integration branch: bug/rebuild-compare
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A merge into an integration branch, and a rebuild of one, compute the admin client's and the manifest's bump against the release on that branch's own history, not a release made from another integration branch
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `.github/actions/version` compares `oclif.manifest.json` and `package.json` with the files of the release on the branch's own history: `git describe --tags --match 'v*' --abbrev=0 HEAD`, the nearest `v*` tag reachable from the commit being released. It still reads the repo's latest release's tag and bumps the version number from it, so it stays above every existing tag. With no reachable `v*` tag, it compares with the latest release, as before. `scripts/version.ts` is unchanged: it already takes the tag to bump from and the files to compare with as separate arguments.
- This holds on every path: a merge into an integration branch (`release.yml`, HEAD is the merge commit), a rebuild (`release.yml`, HEAD is the branch's head) and the pull request's `version` comment (`version.yml`, HEAD is the pull request's merge commit, so the tag reached is the base branch's own last release and the comment shows what the merge releases).
- Both comparisons move, not only the admin client's: the manifest comes from the same downloaded release, so it had the same fault.
- `release.yml` and `version.yml` check out with `fetch-depth: 0`, so history and tags are there for `git describe`.
- `docs/conventions.md` (CI, The next version) says what is compared with.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The manifest was compared with the latest release too (the action downloads both files from one release), so both now compare with the branch's own release.
- First built for rebuilds only, behind an input; the user then widened the task to merges and the `version` comment, so the comparison is always on and the input is gone.
- Agreed with the user: with no `v*` tag reachable from the commit, the comparison falls back to the latest release (it can't happen while `main` carries v0.1.0).
- Agreed with the user: the version number stays one bump above the repo's latest release, even when the comparison is with an older release on the branch's own history (a main-based branch with admin client 1.6.0 releases as 1.0.x).
- Agreed with the user: the composite action is read from the commit being built, so a rebuild only compares with its own history on a branch that contains this change (an integration branch rebased onto `main` after this lands). `release.yml` itself comes from the dispatch's ref.
- Simulated with the release files: `scripts/version.ts` with chore/products-tests-catch-sends's `package.json`, tag v1.0.0 and v0.4.4's files (its `git describe`) gives `1.0.1`, patch, where the failed run gave 2.0.0, major.
- This pull request's own `version` comment read v2.0.0 (major: admin client 2.0.3 to 1.6.0) before the change; with it, it reads a patch.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cli/pull/15
<!-- SECTION:FINAL_SUMMARY:END -->
