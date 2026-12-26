
<!-- BACKLOG.MD GUIDELINES START -->
<!-- backlog.md-instructions-version: 2.0.0 -->
## Backlog.md

This project uses Backlog.md for tasks (plans, acceptance criteria, Q&A), drafts, milestones, docs and project decisions.

- `backlog agent-instructions` — Start here for Backlog work.
- `backlog <command> --help` — Commands and options (record changes via CLI only).
<!-- BACKLOG.MD GUIDELINES END -->

## This repo

This repo holds lume's business documents, the vision and roadmap, decisions that cross deployables,
and every task for every repo. A doc or decision that concerns only one deployable goes in that
deployable's repo instead. README.md describes the layout.

- Every product has a full-picture document from the start; release documents under `roadmap/` hold
  the deliverables. Milestones and tasks exist only for the deliverable that is next.
- Each deliverable is one milestone, named after its release and deliverable ("Cellar: Catalogue"),
  something you can show.
- How tasks and milestones are planned, and the rules a task must meet, are in the `cantilevr:planning`
  skill; `scripts/check-tasks.sh` enforces them.
- Open questions in a doc are the user's to settle: list them as questions, never write an answer as
  settled.
