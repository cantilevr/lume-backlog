---
id: LUME-165
title: lume-api's release can be run by hand to rebuild an integration branch
status: In Progress
assignee: []
created_date: '2026-12-08T20:35:12Z'
updated_date: '2026-12-08T20:41:00Z'
labels: []
dependencies: []
type: chore
project: lume-api
ordinal: 140000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Each code repo's release workflow (`.github/workflows/release.yml`) versions and builds only when a pull request merges into an integration branch. When an integration branch rebases onto `main` (doc-6, Tasks with no milestone: the running milestone rebases after a branch lands), nothing rebuilds it, so its latest release was built from the code before the rebase and landing would deploy it. On 2026-12-08 `chore/parallel-tests` was rebuilt only because a fix pull request happened to merge into it after the rebase. The workflow gains a manual run, given an integration branch, that versions and builds its head exactly as a merge would, recording the version where a merge records it.

Built from: lume-api .github/workflows/release.yml; lume-backlog doc-6, Versions and Tasks with no milestone

Integration branch: chore/rebuild-after-rebase
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Running the release workflow by hand on an integration branch versions, builds and records its head as a merge into it would
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
`release.yml` gains a `workflow_dispatch` trigger with one input, `branch`: the integration branch to rebuild. The same three jobs run for both triggers, so a manual run versions, builds and records the branch's head exactly as a merge into it would:

- **release**: refuses `main` (and anything that isn't a branch on origin), checks out the branch's head and resolves its commit once, so every job uses that one commit even if the branch moves during the run. The version comes from `.github/actions/version` as on a merge: oasdiff compares the head's `openapi.json` and `openapi-admin.json` with the latest release's, a breaking change is major, additions minor, anything else a patch. Then the emails, the arm64 image tagged with the version and the commit, and `gh release create v<version> --target <commit>` with both spec files.
- **clients**: `.github/actions/clients` picks the clients to publish at that version, as on a merge.
- **record**: `scripts/record-version.sh` commits the version to lume-infra's branch of the same name, as on a merge.

What a pull request gives a merge, a manual run takes from the head commit: the commit is the head itself, and the title is the head commit's subject, the squashed `LUME-<n>: <what it does>` of the last pull request that merged, which is what that merge recorded with. The release notes say it was rebuilt by hand, on which branch.

A head that already carries a release tag is refused before anything is built: it has been released, and a second version for the same commit would be a duplicate.

No confirmation is asked for a major: a merge's release takes the bump oasdiff gives, and the `breaking-change` label only gates the pull request before it merges. A rebuild's code has all gone through those pull requests.

The repo's docs that describe releases (`docs/patterns/testing.md`, "The contract"; `docs/modules/platform/web/openapi.md`, "Publishing") say a release also runs by hand on an integration branch.

Checked with actionlint (and its shellcheck of the run scripts). The run itself can only be checked after it merges into `main` (a `workflow_dispatch` workflow is dispatchable only once it is on the default branch).
<!-- SECTION:PLAN:END -->
