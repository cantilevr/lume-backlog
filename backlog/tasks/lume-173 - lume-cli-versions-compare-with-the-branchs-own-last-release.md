---
id: LUME-173
title: lume-cli versions compare with the branch's own last release
status: In Review
assignee: []
created_date: '2026-12-08T21:56:58Z'
updated_date: '2026-12-08T22:23:05Z'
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
- [ ] #1 A merge into an integration branch, and a rebuild of one, compute the admin client's and the manifest's bump against the release on that branch's own history, not a release made from another integration branch
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `.github/actions/version` gets an input, `own-history` (default `false`). When it is `true`, the "Latest release" step still reads the repo's latest release's tag (the version number is still bumped from it, so it stays above every existing tag), but downloads `oclif.manifest.json` and `package.json` from the release on the head's own history instead: `git describe --tags --match 'v*' --abbrev=0 HEAD`. `scripts/version.ts` is unchanged: it already takes the tag to bump from and the two files to compare with as separate arguments.
- Both comparisons move, not only the admin client's: the manifest is compared with the same downloaded release, so it had the same fault (a rebuild compared its commands and flags with another integration branch's).
- `release.yml` passes `own-history: true` only on `workflow_dispatch`, and checks out with `fetch-depth: 0` so tags and history are there for `git describe`. The merge path and `version.yml` are unchanged.
- `docs/conventions.md` (CI, The next version) says what a rebuild compares with.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The manifest was compared with the latest release too (the action downloads both files from one release), so a rebuild now compares both with the branch's own release.
- With no `v*` tag reachable from the head, the rebuild falls back to the latest release, as before. An open question for the user; it can't happen while `main` carries v0.1.0.
- `fetch-depth: 0` applies to every release run; on a merge it only fetches more history, nothing reads it.
- The composite action is read from the commit being released, so a rebuild only compares with its own history on a branch that contains this change (an integration branch rebased onto `main` after this lands). `release.yml` itself comes from the dispatch's ref.
- The merge path has the same fault: this pull request's own `version` comment says merging releases v2.0.0 (admin client 2.0.3 to 1.6.0), because it compares with v1.0.0 from foundation/sign-in. Left unchanged, as the task scopes it to rebuilds.
- Simulated with the release files: `scripts/version.ts` with chore/products-tests-catch-sends's `package.json`, tag v1.0.0 and v0.4.4's files (its `git describe`) gives `1.0.1`, patch, where the failed run gave 2.0.0, major.
<!-- SECTION:NOTES:END -->
