---
name: landing
description: How a lume milestone is landed. Read before landing a milestone, and when the land milestone workflow fails.
---

# Landing a milestone

## 1. Before landing

- Every task in the milestone is Done.
- The user has reviewed the milestone on staging, or on production until staging exists (doc-6), and
  says to land it.

## 2. Land

Trigger the "land milestone" workflow for the milestone. It fast-forwards every repo's `main` to its
integration branch, promotes staging's versions to production, and runs the doc updates (doc-6). Until
staging exists, production already runs those versions, and the workflow points Argo CD and Console's
Pages production branch back to `main`. If a fast-forward fails because `main` moved, stop and tell the
user: the milestone needs rebasing first (doc-6, urgent fixes).

## 3. The docs pull request

Review it with the user, following the docs skill, and answer the questions its description raises.
Landing is finished when the user merges it; the next milestone starts only after that.

If the workflow could not run its agent, follow the doc-updates skill here, with the user.
