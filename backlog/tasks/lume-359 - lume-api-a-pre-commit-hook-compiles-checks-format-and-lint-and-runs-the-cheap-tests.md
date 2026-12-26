---
id: LUME-359
title: >-
  lume-api: a pre-commit hook compiles, checks format and lint, and runs the
  cheap tests
status: Done
assignee: []
created_date: '2026-12-21T03:10:23Z'
updated_date: '2026-12-26T01:48:00Z'
labels: []
dependencies:
  - LUME-353
type: chore
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Locally, lume-api runs only `.githooks/commit-msg` (commitlint). A format, lint, compile or test failure is found by CI after the push, which costs a round trip and a fix-up commit. A `pre-commit` hook in `.githooks/`, which `core.hooksPath` already points at, catches it before the commit exists.

It compiles the code and the tests, checks format (Spotless) and lint (detekt), runs `pnpm --dir emails check` and `pnpm --dir clients check`, and runs the cheap tests: the domain and architecture tests, which LUME-353 separates from the slow ones. The slow tests (use case, web, adapter, database: a Spring context with Postgres from Testcontainers, WireMock, S3Mock or Mailpit) stay in CI, whose `check` job takes about 6.5 minutes.

How it works, the same in every repo:
- A plain script, `.githooks/pre-commit`, like lume-backlog's. No hook tool.
- It checks the whole repo, with the commands CI runs, not only the staged files.
- It only refuses: it never changes or stages a file.

In lume-api:
- It runs everything above on every commit, `emails/` and `clients/` included. Timed on 2026-12-24 with the Gradle daemon warm: compile, format and lint take 1 second when nothing changed and 46 seconds when all of it runs again, the architecture tests 5, `emails/` 1 and `clients/` 3.
- The slow tests run only in CI. There is no `pre-push` hook.

Integration branch: chore/pre-commit-hooks

Docs to update: lume-api `README.md`, the setup line on `core.hooksPath`, and `docs/conventions.md` where it lists the checks.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A commit with a staged Kotlin file that is not formatted is refused, and the message names the file
- [x] #2 A commit with a staged Kotlin file that fails detekt is refused, and the message names the file and the rule
- [x] #3 A commit that leaves the code or the tests not compiling is refused, and the message shows the error
- [x] #4 A commit that leaves a domain or architecture test failing is refused, and the message names the test; no Spring context or container starts
- [x] #5 A commit with a staged file in emails/ or clients/ that fails its check is refused; a commit that passes goes through
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `.githooks/pre-commit`, a plain script, checks the whole repo as the commit would hold it: the staged content, not the working tree, as in lume-cellar and lume-tokens. A file fixed but not staged again is still refused.
- The staged content is written to `build/pre-commit/`, which is ignored and kept between commits, so Gradle only redoes what changed. Only changed files are rewritten, and the working tree and the index are never touched.
- In that copy it runs CI's commands: for `emails/`, install, build (the templates the API compiles with) and `check`; for `clients/`, install and `check`; then `./gradlew check` without `integrationTest` and `buildTest`, plus compiling `buildTest`.
- No `pre-push` hook. Integration tests stay in CI.
- Docs: `README.md` (setup) and `docs/conventions.md` (CI).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The copy can't be under `.git/`: the clients' build fails there with TS2883 errors, though it passes under other folders whose name starts with a dot. `./gradlew clean` removes it, and the next commit builds it again.
- Dependencies are installed in the copy (`--frozen-lockfile --prefer-offline`), not linked from the working tree: `clients/`' workspace links would lead back to the working tree's `mutator`. It also refuses a `package.json` staged without its lockfile.
- `buildTest`, the test of the Gradle build itself, isn't one of the cheap tests, so it is compiled and linted but not run.
- Gradle stops at the first failure, so a commit with several is refused for one at a time.
- Timed: about 45-50 s the first time, 5-10 s when nothing Kotlin changed, up to about 40 s when it did.
- The repo's own `./gradlew test` doesn't read the copy: it passed with a rule-breaking file there.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/156
<!-- SECTION:FINAL_SUMMARY:END -->
