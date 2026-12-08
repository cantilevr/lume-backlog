---
id: LUME-165
title: lume-api's release can be run by hand to rebuild an integration branch
status: Done
assignee: []
created_date: '2026-12-08T20:35:12Z'
updated_date: '2026-12-08T21:30:00Z'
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
- [x] #1 Running the release workflow by hand on an integration branch versions, builds and records its head as a merge into it would
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
`release.yml` gains a `workflow_dispatch` trigger with two inputs: `branch`, the integration branch to rebuild, and `major`, a boolean that confirms a major version. The same three jobs run for both triggers, so a manual run versions, builds and records the branch's head exactly as a merge into it would:

- **release**: first, before anything is checked out or built, takes only an existing integration branch: the input must look like `<a>/<b>`, not start with `refs/`, `lume-` (a task branch) or `renovate/` (a Renovate branch, which would otherwise be released and get a lume-infra branch), and exist on origin; `main`, tags and SHAs fail the shape. It resolves the branch's head SHA there, and checks out, tags and records exactly that SHA, even if the branch moves during the run. It refuses a head that already carries a `v*` tag. The version comes from `.github/actions/version` as on a merge: oasdiff compares the head's `openapi.json` and `openapi-admin.json` with the repo's latest release's; a breaking change is major, additions minor, anything else a patch. A major is refused unless `major` is set, before the build. Then the emails, the arm64 image tagged with the version and the SHA, and `gh release create v<version> --target <sha>` with both spec files, its notes `Rebuild of <branch> at <short sha> (<bump>)`.
- **clients**: `.github/actions/clients` picks the clients to publish at that version, as on a merge.
- **record**: `scripts/record-version.sh` commits the version to lume-infra's branch of the same name, as on a merge.

A merge takes its commit and title from the pull request. A manual run takes them from the head: the commit is the head itself, and the title `record-version.sh` takes its task from is the head commit's subject. That subject is the squashed `LUME-<n>: <what it does>` of the last pull request that merged into the branch.

The repo's docs that describe releases (`docs/patterns/testing.md`, "The contract"; `docs/modules/platform/web/openapi.md`, "Publishing") say how and when to run it.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The user settled how a manual run decides its bump, for all four repos (LUME-165 to LUME-168): the same way a merge does, with oasdiff against the repo's latest release as the merge path counts it. A computed major needs the boolean `major` input, the manual run's equivalent of the `breaking-change` label, and is refused without it. The release note reads `Rebuild of <branch> at <short sha> (<bump>)`.
- The branch is checked with `gh api repos/<repo>/git/ref/heads/<branch>`, which is an exact match and also gives the head SHA, rather than `git ls-remote`, because no repo is checked out yet at that point. The input reaches the shell only through `env`.
- Refusing a head that already carries a release tag: agreed with the user, and added to all four repos. A second version for the same commit would be a duplicate. It is the same check LUME-169's landing makes. Since a dispatch on a tagged head is refused, a clients or record job that failed after a manual run is recovered with "Re-run failed jobs" on that run. That re-runs only the failed job: tagging (`gh release create`) is the release job's last step, and the clients and record jobs that follow it hold no refusal. They read the release job's outputs, which a re-run keeps, so they use the same version and SHA. If `gh release create` itself fails after making the tag, the recovery is to delete that release and tag and dispatch again. `docs/patterns/testing.md` says all of this.
- Refusing `renovate/*` branches: agreed for all four repos after review.
- The record commit in lume-infra (`LUME-<n>: record lume-api <version>`) takes its task from the head commit's subject, since `record-version.sh` needs a task and a manual run has no pull request.
- A manual run shares the `release` concurrency group with merges, so it queues behind a running release. In that group a pending run can cancel another pending one, so a run can be dropped. LUME-169's landing check catches a branch that is left without a release.
- A `workflow_dispatch` workflow can be dispatched only once its file is on the default branch, so the run can't be tried before this lands on `main`.
- Checked: actionlint, with its shellcheck of every `run:` block, passes. I ran the `target` step's script locally against this repo. It refuses `main`, `refs/heads/main`, a task branch, `renovate/kotlin`, a SHA, a tag and a branch that doesn't exist (`chore/nope`, a 404), and it resolves `chore/parallel-tests` to its head SHA. The `head` step's script refuses a commit that is already tagged (`0b1c089`, `v2.0.2`). On an untagged commit, it outputs the commit's subject and `Rebuild of chore/rebuild-after-rebase at f2cb0b8`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/57
<!-- SECTION:FINAL_SUMMARY:END -->
