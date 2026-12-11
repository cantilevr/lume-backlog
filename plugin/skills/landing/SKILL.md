---
name: landing
description: How a lume milestone, or a task's own integration branch, is landed. Read before landing either, and when the land milestone workflow fails.
---

# Landing a milestone or a task's own branch

## 1. Before landing

- Every task in the milestone, or on the branch, is Done.
- Every doc pull request in `lume-backlog` (branch `docs/...`) is merged or closed, drafts included;
  the workflow refuses to land while one is open, or while a task status run is still going.
- The user has reviewed it on staging, or, until staging exists, in production once its integration
  branches reached `main` (doc-6), and says to land it.

A branch already landed is landed again the same way when more joins it (doc-6, Until staging exists):
the run fast-forwards only what changed, and leaves Delivered as it is.

A running milestone is taken to production, until staging exists, whenever the user says enough of it is
worth seeing there (doc-6, Until staging exists): its tasks need not all be Done, but its doc pull
requests are merged or closed as for landing, and it is landed with `deliver` off (section 2), so its
deliverable is not marked Delivered.

## 2. Land

Trigger the "land milestone" workflow in `lume-backlog` with the milestone's title
(`gh workflow run land-milestone.yml -R cantilevr/lume-backlog -f "milestone=Foundation: Sign-in"`), or,
for a task with no milestone, with its integration branch instead (`-f branch=chore/parallel-tests`).
It runs as a dry run by default: its job summary lists what each repo's `main` would do. Show it to the
user, then run it again with `-f dry-run=false`. For a running milestone, add `-f deliver=false` to both
runs; the summary then says the release document stays as it is.

It fast-forwards the `main` of every repo with that integration branch, except
`lume-backlog`, to that branch. It checks every repo before moving any, and skips a repo whose `main`
already has the branch, so running it again is safe. If a repo's `main` and integration branch have
diverged, it stops and names the repo: tell the user, since the branch needs rebasing first (doc-6,
Tasks with no milestone). If a move is refused, its summary gives GitHub's reason; tell the user.

It also refuses, in a dry run too, a branch whose head is not released in a repo with a release
workflow: its summary marks each such repo `refuse` and names them. This happens after a rebase, when
the latest release was built from the code before it (doc-6, Tasks with no milestone). Rebuild the
branch in each repo it names, wait for each run to finish, and land again:

```sh
gh workflow run release.yml -R cantilevr/<repo> -f branch=<integration branch>
```

- `lume-tokens` also needs `-f bump=patch|minor|major`, which it requires: the label its changes since
  its latest release would carry (doc-6, lume-tokens labels). Ask the user which.
- In `lume-api` and `lume-cli`, a run that computes a major version is refused unless `-f major=true`
  confirms it. Show the user its log, and run it again with that only once they agree.

Then, for a milestone, when some repo had its branch and `deliver` is on, it marks the deliverable
Delivered, with the date, in its release document, as a commit to `lume-backlog`'s `main`.

It does not yet promote staging's versions to production (until staging exists, `main` is production).

## 3. The designs

Only once the deliverable is Delivered: a running milestone landed with `deliver` off still needs them.

Delete from `lume-designs` the designs of the pages the milestone built, and from each app's page docs
the links to them: one pull request in `lume-designs`, and one in each app. Agree the list of pages with
the user first.
