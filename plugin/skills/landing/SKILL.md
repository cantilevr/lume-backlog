---
name: landing
description: How a lume milestone is landed. Read before landing a milestone, and when the land milestone workflow fails.
---

# Landing a milestone

## 1. Before landing

- Every task in the milestone is Done.
- Every doc pull request in `lume-backlog` (branch `docs/...`) is merged or closed, drafts included;
  the workflow refuses to land while one is open, or while a task status run is still going.
- The user has reviewed the milestone on staging, or, until staging exists, in production once its
  integration branches reached `main` (doc-6), and says to land it.

A milestone already landed is landed again the same way when a fix joins it (doc-6, Until staging
exists): the run fast-forwards only what changed, and leaves Delivered as it is.

## 2. Land

Trigger the "land milestone" workflow in `lume-backlog` with the milestone's title
(`gh workflow run land-milestone.yml -R cantilevr/lume-backlog -f "milestone=Foundation: Sign-in"`).
It runs as a dry run by default: its job summary lists what each repo's `main` would do. Show it to the
user, then run it again with `-f dry-run=false`.

It fast-forwards the `main` of every repo with the milestone's integration branch, except
`lume-backlog`, to that branch. It checks every repo before moving any, and skips a repo whose `main`
already has the branch, so running it again is safe. If a repo's `main` and integration branch have
diverged, it stops and names the repo: tell the user, since the milestone needs rebasing first (doc-6,
urgent fixes). If a move is refused, its summary gives GitHub's reason; tell the user.

Then, when some repo had the milestone's branch, it marks the deliverable Delivered, with the date, in
its release document, as a commit to `lume-backlog`'s `main`.

It does not yet promote staging's versions to production (until staging exists, `main` is production).

## 3. The designs

Delete from `lume-designs` the designs of the pages the milestone built, and from each app's page docs
the links to them: one pull request in `lume-designs`, and one in each app. Agree the list of pages with
the user first.
