---
id: LUME-18
title: CI
status: In Progress
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-27T15:07:00Z'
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
- [ ] #1 Every PR runs `./gradlew check` and commitlint on its commits and its title
- [ ] #2 A PR template with "Plan", "Implementation notes" and "Docs to update"; a commit-msg hook calling commitlint through pnpm dlx; Renovate's weekly group, with `LUME-0:` commits, passing `renovate-config-validator`
- [ ] #3 Task status is reported through LUME-4
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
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
