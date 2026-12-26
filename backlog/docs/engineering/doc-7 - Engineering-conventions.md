---
id: doc-7
title: Engineering conventions
type: guide
created_date: '2026-11-20T12:34:00Z'
updated_date: '2026-12-25T19:12:00Z'
---
The rules every lume repo follows. A repo's own conventions (its language style, its folder layout) live
in that repo. How work moves from a task to production is in the Development lifecycle.

## Commits

- The subject is `LUME-<n>: <what it does>`, with the id of the task in `lume-backlog`. Work with no
  task uses `LUME-0`.
- A subject line only: no description and no trailers (no `Co-Authored-By`).
- You author every commit, except those of `lume-bot`, lume's GitHub App: a version recorded in
  `lume-infra`, a task's status in `lume-backlog`, and landing's fast-forwards (see `lume-infra`'s
  docs).
- commitlint enforces these rules, with a copy of the same configuration in each repo:
  - a header pattern for `LUME-<n>: <what it does>`, at most 72 characters;
  - `body-empty` and `footer-empty`, so no description and no trailers;
  - `defaultIgnores: false`, so merge and `fixup!` commits are refused too;
  - locally, in a `commit-msg` hook (in `lume-api` the hook calls it through `pnpm dlx`), from
    `.githooks/`, turned on in each clone with `git config core.hooksPath .githooks`;
  - in CI, on every pull request's commits and on its title, since the title becomes the squashed
    commit.

## CI

Every pull request runs build, format check, lint, type check, tests and commitlint, and nothing merges
unless they all pass. `lume-tokens` pull requests also need a release label, `lume-api` pull requests
also run oasdiff, and `lume-cli` pull requests also compare their command manifest. While the
`cantilevr` organisation is on GitHub's free plan, its private repositories can't protect a branch, so
this is kept by hand: a pull request is merged only when CI passes.

A code repo's `pre-commit` hook, from `.githooks/` like `commit-msg`, runs CI's cheap checks before each
commit. It checks the staged content, not the working tree, and only refuses: it never changes or stages
a file. The build and the end-to-end tests stay in CI.

## Dependencies

- Renovate runs on every repo. Minor and patch updates come grouped in one weekly pull request. Its
  commits and titles start `LUME-0:`, through its `commitMessagePrefix`, so commitlint passes them.
- New versions of every `@cantilevr` package get their own pull request in each app.
- Every Renovate pull request is merged by hand. A major upgrade gets fixed in the same pull request,
  and so does a minor or patch that deprecates something a repo uses. Lint enforces it in lume-console,
  lume-cli, lume-tokens and lume-site (`@typescript-eslint/no-deprecated`) and the build in lume-api
  (`allWarningsAsErrors`); elsewhere it is left to review.

## Testing

- Test behaviour, not configuration. Every piece of logic gets a test at the level that owns it.
- Business rules: unit tests.
- The API's data access: tests against a real Postgres.
- The apps: a few end-to-end tests each, for the paths that matter most (signing in, adding a wine,
  opening a catalogue).
- No coverage percentage target.

## Style

- Style is enforced in the most automatic layer that can hold it: the formatter and linter first, then
  structural tests, then the repo's written conventions.
- A style miss found in review becomes a rule in that layer, in the same task.

## Language and characters

- Code, comments, commits and docs are in English. Product copy is in Portuguese.
- Code and docs are written in ASCII: no typographic quotes, dashes, ellipses or arrows. Product copy,
  words of other languages, emoji and currency symbols keep their own characters.

## Docs in code repos

- A doc describes the present. Reasons and history live in git.
- Tables for anything with structure; mermaid for diagrams. A mermaid label holds no `;` or `#`, which
  mermaid reads as syntax.
- A doc changes in the pull request that changes what it describes.

## Comments

- Write a comment only for what the code does not already say: a non-obvious constraint, a measured
  reason for an unusual choice, or a pointer to the doc that explains it.
- No narrating, no comment that restates the line below it, no doc block added for its own sake, no
  section banners. Long reasoning goes in a doc, and the comment points to it.
