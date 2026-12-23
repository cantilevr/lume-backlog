---
name: task
description: How a lume task is implemented in a code repo, from reading it to its pull request. Read before starting, implementing, committing or opening a pull request for a LUME task in lume-api, lume-console, lume-cellar, lume-site, lume-tokens, lume-cli, lume-designs, lume-brand, lume-infra or lume-backlog, and before answering a review on one.
---

# Implementing a lume task

## 1. Read first

- Pull `lume-backlog`, then read the task: `BACKLOG_CWD=../lume-backlog backlog task view LUME-<n> --plain`.
- Its deliverable in the release document, and the product and app documents it names.
- The Glossary; the System overview if the task touches a deployable, a package, an address or the
  infrastructure; the Engineering conventions; and this repo's own docs.

## 2. Branch

- Branch from the task's integration branch: its milestone's, named after the milestone in lower case
  with its release and deliverable separated by a slash ("Cellar: Catalogue" is `cellar/catalogue`); or,
  for a task with no milestone, the one its description names (`Integration branch: chore/...`; doc-6,
  Tasks with no milestone). If it does not exist in this repo yet, create it from `main` and push it.
- Name the task branch `lume-<n>/<what-it-does>` (`lume-12/add-wines`).
- In `lume-backlog`, the task branch comes from `main` and its pull request goes back into `main`
  (doc-6, "lume-backlog's own tasks").

## 3. Plan

- Before implementing, open the task's pull request as a draft, with your plan in the template's "Plan"
  section: how you will build the task, from what you read. A branch needs a commit to open one, so
  start it with an empty commit (`git commit --allow-empty -m "LUME-<n>: <what it does>"`). Its CI
  copies the plan onto the task and moves it to In Progress.

## 4. Build

- Build the task's one outcome and nothing else. Something else worth doing becomes a draft for the
  user, not part of this pull request.
- This repo's own docs (its README and `docs/`) are updated to match the code, in the same pull request.
- In `lume-api`, the module's docs (its layer files, and each use case's file) are updated to match the
  code, in the same pull request; the reviewer checks they match.
- In an app, its patterns and page docs are updated to match the code, in the same pull request; the
  reviewer checks they match. Each task links the page doc and the design states it implements.
- Every acceptance criterion gets a test, or, where no test can reach it, a check on staging that the
  pull request describes.
- A choice the documents do not settle, or a departure from what they say, is asked, never decided.
  Once agreed, it goes under "Docs to update".
- Add to the "Implementation notes" section as you go: what you found and decided that the code and the
  plan do not say. Keep the plan current when it changes.

## 5. Review

- Once the task is built and green, spawn a reviewer with a fresh context. Brief it with the task, its
  acceptance criteria, the decisions already agreed and the documents to check against; never with
  your own reasoning about the code.
- Both of you defend the code's quality, not its coverage, and argue to get the best code, not to
  win. A finding names a state the app can reach and what goes wrong in it; a case that cannot happen
  is not a finding. Code the task does not need (guards for impossible states, layers, options,
  generality) is a finding too.
- Answer each finding with your reasoning: agree and fix it, propose a better fix, or argue against
  it. The reviewer weighs your answer and either concedes or answers it, and reviews each fix as new
  code. A point is settled when you both agree on it.
- Fix in new commits, and continue the same reviewer until every point is settled. A point still open
  after three rounds goes into the pull request's description with both arguments, for the user to
  settle.
- Only then mark the pull request ready for review.

## 6. Commit

- `LUME-<n>: <what it does>`: a subject line only, no description, no trailers. Commit as often as is
  useful.
- Once the pull request is ready for review, each round of review fixes is a new commit, never an
  amend or a force-push, so the user can review only what changed.

## 7. Pull request

- Into the integration branch it branched from. Its title is `LUME-<n>: <what it does>`, and it
  becomes the squashed commit.
- When it is reviewed (§5), mark it ready for review; the task moves to In Review, and to Done when it
  merges, with the plan and notes copied again each time.
- Its description lists each acceptance criterion and the test or check that verifies it, and a "Docs to
  update" section: what this task changed in a `lume-backlog` document, each item naming the document
  and the section, or "none". It is applied in a `lume-backlog` pull request when this one merges
  (doc-6, Doc updates). In `lume-backlog`, the documents change in the task's own pull request instead.
- In `lume-tokens`, add the release label (doc-6).

## 8. Never

- Write to `lume-backlog`, except in a `lume-backlog` task. Task status follows the pull request.
- Merge the pull request. The user does.
