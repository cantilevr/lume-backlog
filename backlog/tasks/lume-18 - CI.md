---
id: LUME-18
title: CI
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-27T15:21:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-17
  - LUME-4
type: chore
project: lume-api
ordinal: 18000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: doc-7 Commits, CI; lume-api docs/conventions.md CI
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Every PR runs `./gradlew check` and commitlint on its commits and its title
- [x] #2 A PR template with "Plan", "Implementation notes" and "Docs to update"; a commit-msg hook calling commitlint through pnpm dlx; Renovate's weekly group, with `LUME-0:` commits, passing `renovate-config-validator`
- [x] #3 Task status is reported through LUME-4
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From LUME-18, doc-7 (Commits, CI, Dependencies) and `docs/conventions.md` (CI). lume-infra already has each piece, so this follows its versions:

- **Task status:** `report-task-status.yml` calls lume-backlog's `send-task-status.yml` with `secrets: inherit`. lume-api already holds `LUME_BOT_APP_ID` and `LUME_BOT_PRIVATE_KEY`. It's this PR's first commit, so the PR reports its own stages.
- **`./gradlew check`:** a `check.yml` workflow sets up Temurin 25 with `actions/setup-java` and Gradle with `gradle/actions/setup-gradle`, then runs `./gradlew check`. It runs on every pull request, and on pushes to `main` so the Gradle cache gets written.
- **commitlint:**
  - `commitlint.config.mjs` is a copy of lume-infra's.
  - `commitlint.yml` checks the PR's commits and its title, as lume-infra's does.
  - `.githooks/commit-msg` calls commitlint through `pnpm dlx --package @commitlint/cli@<version>`, as doc-7 says for lume-api.
- **PR template:** `.github/pull_request_template.md`, lume-infra's, with Plan, Implementation notes, Acceptance criteria and Docs to update.
- **Renovate:**
  - `renovate.json` is lume-infra's: `config:recommended`, `commitMessagePrefix: "LUME-0:"`, the weekly minor-and-patch group, and the regex manager for pinned `--package` versions in `.githooks/` and the workflows.
  - Gradle's version catalog and wrapper are covered by Renovate's built-in managers.
  - `renovate-config.yml` runs `renovate-config-validator --strict` when `renovate.json` changes.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Versions:** the actions are at their current majors: `actions/checkout@v7`, `actions/setup-java@v6`, `gradle/actions/setup-gradle@v6`. The validator is `renovate@45.3.0` and commitlint is `@commitlint/cli@21.2.4`, the same commitlint as lume-infra. lume-infra's own workflows are still on `checkout@v4` and `renovate@44`; Renovate will bring them up.
- **The hook through `pnpm dlx`:** `pnpm dlx --package @commitlint/cli@21.2.4 commitlint --edit "$1"`. Renovate's regex manager already matches `--package <name>@<version>`, so the hook's pin is kept current too. `--edit` needs a git repository, as a hook always has.
- **The Gradle cache:** `setup-gradle` writes its cache only from the default branch. That's why `check.yml` also runs on pushes to `main`. Until a push to `main` runs, each PR starts cold; this one took 3m15s.
- **The task-status workflow came first,** as the PR's opening commit, so this PR reported itself: opening it moved LUME-18 to In Progress (`c956744` in lume-backlog).
- **Verified:**
  - CI ran the full `./gradlew check`: `spotlessCheck`, `detektMain`, `test`, `buildTest`.
  - The PR title set to "run the checks" failed commitlint (`type-empty`, `subject-empty`, run 46022628142), and passed again once restored.
  - Locally, the hook refused `bad message` with the same errors and made no commit.
- **Turning the hook on:** each clone runs `git config core.hooksPath .githooks`, as doc-7 says. This clone has it on.
- **Not checked here yet:** oasdiff waits for the committed spec in LUME-19.
- **Kover is out:** the docs said `./gradlew check` produced Kover's coverage report, but LUME-16 never added Kover. The user chose to drop it from the docs rather than add it.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/3
<!-- SECTION:FINAL_SUMMARY:END -->
