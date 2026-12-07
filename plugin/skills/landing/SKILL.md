---
name: landing
description: How a lume milestone is landed. Read before landing a milestone, and when the land milestone workflow fails.
---

# Landing a milestone

## 1. Before landing

- Every task in the milestone is Done.
- The user has reviewed the milestone on staging, or, until staging exists, in production once its
  integration branches reached `main` (doc-6), and says to land it.

## 2. Land

Trigger the "land milestone" workflow in `lume-backlog` with the milestone's title
(`gh workflow run land-milestone.yml -R cantilevr/lume-backlog -f "milestone=Foundation: Sign-in"`).
It runs as a dry run by default: its job summary lists what each repo's `main` would do. Show it to the
user, then run it again with `-f dry-run=false`. It fast-forwards every repo's `main` to its
integration branch, promotes staging's versions to production, and runs the doc updates (doc-6). A
repo already fast-forwarded is skipped, so running it again is safe. If a fast-forward fails because
`main` moved, the workflow stops and names the repo; it checks every repo before moving any. Stop and
tell the user: the milestone needs rebasing first (doc-6, urgent fixes).

## 3. The docs pull request

Review it with the user, following the docs skill, and answer the questions its description raises.
Landing is finished when the user merges it; the next milestone starts only after that.

If the workflow could not run its agent, follow the doc-updates skill here, with the user.
