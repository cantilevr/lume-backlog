---
id: LUME-7
title: CI and publishing
status: Done
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-28T14:01:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-6
type: chore
project: lume-tokens
ordinal: 7000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: doc-6 Versions, lume-tokens labels
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A PR without exactly one of major, minor, patch, no-release fails CI
- [x] #2 A merge into the integration branch publishes @cantilevr/lume-tokens to GitHub Packages at 0.1.0 first, then at the version the label calls for, tagged in git; a push to main never releases
- [x] #3 commitlint locally and in CI, a PR template with "Plan", "Implementation notes" and "Docs to update", Renovate's weekly group, with `LUME-0:` commits, passing `renovate-config-validator`, task status through LUME-4
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- **Labels.** Create `major`, `minor`, `patch` and `no-release` in the repo. `scripts/version.sh <labels> <latest tag>` prints the next version: it fails unless exactly one of the four is on the pull request; with no earlier release, `major`/`minor`/`patch` give 0.1.0; after that, the label's bump; `no-release` gives no release.
- **version.yml**, on every pull request (opened, synchronize, reopened, labeled, unlabeled): runs the script, fails without exactly one label, and into an integration branch comments the version merging it releases, as `lume-api` does. It runs into `main` too, so Renovate's pull requests carry `no-release`.
- **release.yml**, on a pull request closed as merged into a base other than `main`: builds the merge commit, sets the computed version in `package.json` (never committed), publishes `@cantilevr/lume-tokens` to GitHub Packages, then creates the GitHub release `v<version>` on that commit, which makes the tag. Nothing runs on a push, so landing's fast-forward of `main` never releases.
- **check.yml**, on every pull request and push to `main`: install, build, format check, lint, type check (doc-7 CI; no tests, agreed with you). ESLint with typescript-eslint, and Prettier with a 100-character line, as lume-console and lume-cli's conventions have them.
- **Commits.** `commitlint.config.mjs`, `.githooks/commit-msg` through `pnpm dlx` and `commitlint.yml`, copied from `lume-api`; the PR template; `renovate.json` with the weekly group and `LUME-0:` prefix, and `renovate-config.yml`. `report-task-status.yml` came in LUME-6.
- The repo docs gain a "Checks and releases" section.
- This pull request's own label is `minor`: the first release adds every token, at 0.1.0, which LUME-8 installs.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The label check reads the labels from the API when it runs, not from the event, and a newer run cancels an older one: otherwise the push before a label is added leaves a failed `version` check beside the passing one, and re-running it replays the old labels.
- The label check runs on pull requests into `main` too (the AC says "a PR"); Renovate's go there, so `renovate.json` labels them `no-release`. One that changes the build's output gets relabelled by hand.
- With no earlier release, `major`, `minor` and `patch` all give 0.1.0; `no-release` releases nothing. This pull request is `minor`, so its merge publishes 0.1.0, which LUME-8 installs.
- Publish runs before the release, so a failed publish leaves no tag; the version is set with `npm pkg set` in the runner only.
- Lint and format follow lume-console's and lume-cli's conventions: ESLint with typescript-eslint, Prettier's defaults with a 100-character line. Prettier skips `*.md`, so the docs' tables stay as written.
- TypeScript is 6.0.3, not 7: typescript-eslint 8 supports TypeScript below 6.1.
- ESLint is 10.15.0: 10.16.0 is younger than pnpm's `minimumReleaseAge`, and pnpm 12 refuses it rather than install it.
- pnpm 12 fails an install on unapproved build scripts; `pnpm-workspace.yaml` denies the two there are (`patch-package` postinstalls in style-dictionary and `@bundled-es-modules/glob`), and the build works without them.
- `report-task-status.yml` came in LUME-6, agreed with you.
- `scripts/version.sh`'s tests were written and dropped, agreed with you; the version comment on each pull request shows its result before merging.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-tokens/pull/2
<!-- SECTION:FINAL_SUMMARY:END -->
