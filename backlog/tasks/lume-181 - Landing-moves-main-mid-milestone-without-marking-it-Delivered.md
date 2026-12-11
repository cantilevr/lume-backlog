---
id: LUME-181
title: Landing moves main mid-milestone without marking it Delivered
status: In Progress
assignee: []
created_date: '2026-12-11T00:22:07Z'
updated_date: '2026-12-11T00:23:00Z'
labels: []
dependencies: []
type: chore
project: lume-backlog
ordinal: 155000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
doc-6 (Until staging exists) says that while a milestone runs, each repo's `main` is fast-forwarded to its integration branch whenever enough of it is worth seeing in production. The "land milestone" workflow can't do it: given the milestone, a real run always marks the deliverable Delivered in its release document, and given a branch it accepts only a task's own (`chore/`, `bug/`, `docs/`, `spike/`), so it refuses `cellar/catalogue`. On 2026-12-11 Cellar: Catalogue's first slice was done (LUME-142) with 21 of its tasks still To Do, and nothing could take it to production.

Built from: lume-backlog .github/workflows/land-milestone.yml, scripts/land-milestone.sh; doc-6, From task to production and Until staging exists; plugin/skills/landing/SKILL.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Landing a milestone can be told not to mark its deliverable Delivered: it fast-forwards each repo's main as it does now, with every check it makes now, and leaves the release document as it is
- [ ] #2 Landing a milestone with nothing said marks it Delivered, as it does now
- [ ] #3 doc-6 and the landing skill say how to take a running milestone to production
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
The "land milestone" workflow gets a `deliver` input, a boolean that is on unless it's turned off. Off, a milestone's run fast-forwards every repo's `main` as it does now, with the same checks (open doc pull requests, task status runs, diverged branches, unreleased heads), and skips "Mark the deliverable Delivered".

1. **`.github/workflows/land-milestone.yml`**:
   - A `deliver` input: `boolean`, `default: true`, described as the milestone's only. A branch's run never marks anything, so the input does nothing there.
   - The "Mark the deliverable Delivered" step also needs `inputs.deliver`.
   - When it's off, the job summary says the release document stays as it is, in a dry run too, so the dry run shows what the real run will do.
2. **`scripts/land-milestone.sh`**: unchanged. It never marked anything; the workflow does.
3. **doc-6**:
   - From task to production, step 5: it marks the deliverable Delivered unless told not to.
   - Until staging exists: a running milestone goes to production by landing it with `deliver` off.
4. **The landing skill**:
   - Section 1: taking a running milestone to production needs neither every task Done nor the user's review, only the user saying so and no doc pull request open.
   - Section 2: the command with `-f deliver=false`.
<!-- SECTION:PLAN:END -->
