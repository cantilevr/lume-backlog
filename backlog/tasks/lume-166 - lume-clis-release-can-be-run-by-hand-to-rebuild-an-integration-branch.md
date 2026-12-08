---
id: LUME-166
title: lume-cli's release can be run by hand to rebuild an integration branch
status: Done
assignee: []
created_date: '2026-12-08T20:35:15Z'
updated_date: '2026-12-08T21:30:00Z'
labels:
  - cli
dependencies: []
type: chore
project: lume-cli
ordinal: 141000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Each code repo's release workflow (`.github/workflows/release.yml`) versions and builds only when a pull request merges into an integration branch. When an integration branch rebases onto `main` (doc-6, Tasks with no milestone: the running milestone rebases after a branch lands), nothing rebuilds it, so its latest release was built from the code before the rebase and landing would deploy it. On 2026-12-08 `chore/parallel-tests` was rebuilt only because a fix pull request happened to merge into it after the rebase. The workflow gains a manual run, given an integration branch, that versions and builds its head exactly as a merge would, recording the version where a merge records it.

Built from: lume-cli .github/workflows/release.yml; lume-backlog doc-6, Versions and Tasks with no milestone

Integration branch: chore/rebuild-after-rebase
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Running the release workflow by hand on an integration branch versions, builds and publishes its head as a merge into it would
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `release.yml` gains a `workflow_dispatch` trigger with a required `branch` input (the integration branch to rebuild) and a boolean `major` input (false by default). Before anything is checked out or built, a manual run refuses a `branch` that is not an existing integration branch: it must look like `<a>/<b>`, not start with `refs/`, `lume-` (a task branch) or `renovate/`, not be `main`, and exist as a branch (`git ls-remote --exit-code --heads`). Its head SHA is resolved there, and that SHA is what is checked out and tagged. A head that already carries a `v*` tag (`git ls-remote --tags`) is refused as already released. A failed run is recovered with "Re-run failed jobs": tagging is the last step, so a failed run has not tagged.
- The one `release` job serves both triggers. It checks out the merge commit for a merge, or the branch's head for a manual run, and records that commit as the one it tags. Everything after (`./.github/actions/version`, the publish, the GitHub release with `oclif.manifest.json` and `package.json`) is the same, so a manual run versions, builds, publishes and tags exactly as a merge would, in the same `release` concurrency group.
- The version: `.github/actions/version` compares the checked-out code with the repo's latest GitHub release, as the merge path counts it (the larger of the command manifest's bump and the admin client upgrade's, at least a patch). A manual run that computes a major fails before publishing anything unless `major` is set, naming the version and the reason.
- The release notes of a manual run read `Rebuild of <branch> at <short sha> (<bump>)`, the convention shared with lume-api, lume-console and lume-tokens.
- `docs/conventions.md`, CI: the `release` row says it also runs by hand, and a paragraph says when and how.
- Checked with actionlint and the repo's `check`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The manual-run bump and the major confirmation were agreed with the user for all four repos: the bump is computed as a merge computes it, and a computed major needs the `major` input.
- `workflow_dispatch` is offered only once the workflow is on `main`, so a manual run is possible only after `chore/rebuild-after-rebase` lands.
- Checked locally: `actionlint`; `pnpm build && pnpm check` (format, lint, types, 124 tests). The version a manual run would compute on this branch, worked out read-only with `scripts/version.ts` against the latest release's files: 0.4.3, patch. Nothing was run that tags or publishes.
- The branch guard was checked locally with the same script, read-only against this repo: `main`, `refs/heads/main`, a tag, a SHA, `lume-166/release-by-hand` and a missing `chore/nope` are refused; `chore/rebuild-after-rebase` and `foundation/sign-in` resolve to their head SHAs.
- A manual run shares the `release` concurrency group with merges, where a newer pending run cancels an older pending one (a run in progress is never cancelled). A branch left without a release that way is caught by LUME-169's landing check.
- Agreed with the user: a manual run refuses a head that is already released, and Renovate's branches.
- Checked locally against this repo, read-only, with the step's own script: `renovate/foo-1.x` and `lume-1/x` are refused by name; `foundation/sign-in`'s head is refused as already released as v0.4.2; `chore/rebuild-after-rebase` (no tag on its head) resolves to its SHA.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cli/pull/12
<!-- SECTION:FINAL_SUMMARY:END -->
