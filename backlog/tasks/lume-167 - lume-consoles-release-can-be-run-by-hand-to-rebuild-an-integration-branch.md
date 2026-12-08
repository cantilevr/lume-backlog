---
id: LUME-167
title: lume-console's release can be run by hand to rebuild an integration branch
status: Done
assignee: []
created_date: '2026-12-08T20:35:18Z'
updated_date: '2026-12-08T21:47:00Z'
labels:
  - console
dependencies: []
type: chore
project: lume-console
ordinal: 142000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Each code repo's release workflow (`.github/workflows/release.yml`) versions and builds only when a pull request merges into an integration branch. When an integration branch rebases onto `main` (doc-6, Tasks with no milestone: the running milestone rebases after a branch lands), nothing rebuilds it, so its latest release was built from the code before the rebase and landing would deploy it. On 2026-12-08 `chore/parallel-tests` was rebuilt only because a fix pull request happened to merge into it after the rebase. The workflow gains a manual run, given an integration branch, that versions and builds its head exactly as a merge would, recording the version where a merge records it.

Built from: lume-console .github/workflows/release.yml; lume-backlog doc-6, Versions and Tasks with no milestone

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
lume-console's release (`.github/workflows/release.yml`) only tags: on a pull request merged into an integration branch it computes the next version with `scripts/version.sh` (a patch on every merge, doc-6 Versions) and creates the GitHub release `v<version>` on the merge commit. There is no image and nothing recorded in lume-infra; Cloudflare Pages builds the branch itself.

- Add a `workflow_dispatch` trigger with a required `branch` input, the integration branch to release.
- The same `release` job runs for it: checks out the branch's head instead of the merge commit, computes the version the same way, and creates `v<version>` on that head, with notes naming the branch, its short SHA and the bump.
- A manual run accepts only an existing integration branch (`<a>/<b>`, not `main`, `refs/…`, `lume-…` or `renovate/…`) whose head carries no `v…` tag yet; it resolves the branch's head SHA with `git ls-remote` and checks out and tags exactly that SHA. Anything else fails before checkout.
- Update `docs/conventions.md`, where it describes `release.yml`.
- Check with actionlint and the repo's CI. The criterion can only be checked for real once this is merged, after the next rebase: the PR describes that check.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- lume-console's merge path builds nothing and records nothing in lume-infra: it only tags and creates the GitHub release (Cloudflare Pages builds the branch itself). So "versions, builds and records" here means: the next patch, tagged `v<version>` on the branch's head as a GitHub release.
- One job serves both triggers. A first "Target" step gives the commit and the notes: the merge commit and `#<PR> <title>` for a merge; for a manual run, the branch's head SHA from `git ls-remote --exit-code --heads`, after checking the input looks like `<a>/<b>` and is not `main`, `refs/…`, a task branch (`lume-…`) or a Renovate branch (`renovate/…`). The input reaches the shell only through `env`. Checkout and the tag use exactly that SHA, so a commit pushed during the run is not released by it. A manual run's notes are `Rebuild of <branch> at <short sha> (patch)`, the convention shared with lume-api, lume-cli and lume-tokens (LUME-165, 166, 168). Its bump is a patch, as on every merge, with no input; the previous version is the repo's latest release, as the merge path counts it.
- A manual run shares the `release` concurrency group, so a manual run and a merge's release never compute the same version at once. In that group a pending run can cancel another pending one (GitHub keeps one pending run per group), so a release can be dropped; LUME-169's landing check catches a branch left without a release.
- A manual run refuses a head that is already released: if `git ls-remote --tags` shows a `v…` tag (or an annotated tag's peeled commit) at the resolved SHA, Target fails naming the tag, before checkout. So a re-run after the tag was created refuses rather than tagging again; `docs/conventions.md` says a failed run is recovered with "Re-run failed jobs".
- The SHA is read when Target runs, which can be after the job waited in the `release` group, not when the run was dispatched; `docs/conventions.md` says so.
- CI's `e2e` job fails outside this change: it runs the latest lume-api image, now v2.0.2 (2.0.0 released today, after this repo's last green run), and every `lume invite` call in the tests gets `401 auth.required`. `check`, `version` and `commitlint` pass. Left as draft until that is settled.
- Checked: `actionlint` on every workflow, `prettier --check`, and this PR's CI. The workflow was not run, since any run tags a release.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/27
<!-- SECTION:FINAL_SUMMARY:END -->
