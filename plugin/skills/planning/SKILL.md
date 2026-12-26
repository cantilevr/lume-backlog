---
name: planning
description: How lume's work is planned into milestones and tasks, and the rules every task meets. Read before creating, changing, splitting or reordering a milestone, task or draft in lume-backlog, before cutting a release's next deliverable into a milestone, and before starting a milestone.
---

# Planning lume's work

## 1. Read first

- The release document under `roadmap/`: which deliverable is next, and what it brings to each
  product and app.
- The product and app documents that deliverable names, and the Glossary.
- The Development lifecycle (doc-6), and `backlog agent-instructions task-creation`.

## 2. Milestones

- Each deliverable is one milestone, named after its release and deliverable ("Cellar: Catalogue"),
  something you can show.
- Only the next deliverable gets a milestone. One milestone is implemented at a time; while it is, the
  next one is prepared.
- Before a release's first milestone, its whole design is drawn and signed off together. In
  `lume-api`: every class it builds, `shared`'s and `platform`'s included, by module and layer, and
  every use case's own file with its complete flow through every class. In each app it touches: its
  patterns, every page's doc (each state, with its text in both languages), and every state's design
  in `lume-designs`. Each task's diagrams, page docs and design states are cut from them.

## 3. Tasks

- A task is one outcome someone can check, in one repo, small enough for the user to review in one
  sitting. If it needs a description of several things to make sense, it is two tasks.
- Work across repos is split into one task per repo, linked by dependencies (LUME-13 depends on
  LUME-12).
- A task that creates or changes structure in `lume-api` carries a mermaid `classDiagram` of it, and
  the `sequenceDiagram` of each flow it changes inside the server, signed off with the task.
- What a guest or staff member goes through (the user-facing flows) is settled in the task's acceptance
  criteria; when the task merges, those flows move into the product document through "Docs to
  update".
- A task is done when its acceptance criteria are verified, CI is green, and "Docs to update" is noted
  if it changed what a document says. Backlog adds these as its Definition of Done.

## 4. The fields

| Field | Rule |
|---|---|
| Type | Required. `feature`: new behaviour. `bug`: works differently from what a document or criterion says. `chore`: upkeep with no change in behaviour (dependencies, tooling, infrastructure). `docs`: documents only. `spike`: a time-boxed investigation whose result is a finding, not code |
| Repo | Required: exactly one repo label, the repo the task changes (`lume-api`) |
| Milestone | Required for a `feature`. A task of another type may have none; in a code repo, its description then names its integration branch, `Integration branch: <type>/<what-it-does>`, shared by the tasks that land together (doc-6, Tasks with no milestone) |
| Labels | The product or app the outcome is for: `cellar`, `console`, `cli`, `site`; left out when it only repeats the repo (`cellar` in `lume-cellar`), kept on any other repo's task. A new product's or repo's label is added to `backlog/config.yml` when it starts |
| Acceptance criteria | One to five, written as behaviour someone can check, never as implementation. Each becomes a test or a check on staging |
| Status | `To Do`, `In Progress` (draft pull request open), `Blocked` (parked, set by hand), `In Review` (pull request ready for review, waiting for the user), `Done`; it follows the pull request (doc-6) |

Assignees and subtasks are not used. Anything not yet decided (an idea, a bug noticed in passing) is a
draft until it is planned.

`scripts/check-tasks.sh` enforces these rules on every commit and in CI. Never work around it; fix the
task.

## 5. Agree it with the user

Show the milestone and its tasks in chat (outcomes, criteria, dependencies) and create them only after
the user signs off. A fork the plan depends on is asked, never decided.

## 6. Starting a milestone

Mark the deliverable In progress in its release document. Each repo's integration branch is created by
the milestone's first task in that repo.
