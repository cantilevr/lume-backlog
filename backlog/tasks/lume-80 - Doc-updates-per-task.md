---
id: LUME-80
title: Doc updates per task
status: Done
assignee: []
created_date: '2026-11-27T01:14:00Z'
updated_date: '2026-12-07T12:58:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-79
type: chore
project: lume-backlog
ordinal: 80000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 7: Landing.

Built from: doc-6 Doc updates; plugin/skills/doc-updates/SKILL.md; agreed in chat: a task's docs are updated when it merges, not when its milestone lands
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 When a code repo's task pull request merges with a "Docs to update" other than "none", Claude Code's GitHub Action applies it, following the doc-updates skill, in a lume-backlog pull request titled `LUME-<n>: apply the docs of <repo>#<pr>`; "none" opens nothing
- [x] #2 doc-6 and the skills say a task changes its own repo's docs in its pull request, and its "Docs to update" names only lume-backlog's
- [x] #3 The land milestone workflow refuses to land while a doc pull request is open in lume-backlog
- [x] #4 Landing marks the deliverable Delivered, with the date, in its release document; the landing skill deletes the landed pages' designs by hand
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Documents are updated when each task merges, not when its milestone lands (agreed in chat).

- `scripts/section.sh`: prints a level-two section of a pull request description, without the template's comments. `move-task.sh` uses it instead of its own copy.
- `task-status.yml` gets a second job, `docs`, on a `merged` event from any repo but `lume-backlog`. It reads the pull request's "Docs to update"; when it is not "none", Claude Code's GitHub Action (on `CLAUDE_CODE_OAUTH_TOKEN`) applies it following the doc-updates skill and writes the pull request's description. The job then commits as lume-bot on `docs/<repo>-<pr>` and opens `LUME-<n>: apply the docs of <repo>#<pr>` into `main`. The agent can edit files but not push; the job does that.
- `land-milestone.sh` stops while any `docs/` pull request is open in `lume-backlog`, dry run included.
- `scripts/mark-delivered.sh` marks the milestone's deliverable `Delivered <date>` in its release document; the land milestone workflow runs it after the fast-forwards, and commits it to `main` as lume-bot.
- In this pull request, since its docs are in this repo: doc-6 (Task status, lume-backlog's own tasks, Doc updates), doc-33 (Sign-in's Brings), the doc-updates, landing, task and planning skills, and the pull request template's comment.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The agent gets `--add-dir` on the runner's temp folder, where it reads the description and writes the pull request's body; the job commits everything it changed in the checkout, so the body stays out of the commit.
- If the agent applies nothing (every item was another repo's), the pull request still opens, empty, so its questions reach the user.
- A `docs/<repo>-<pr>` branch that already has a pull request, open or closed, is skipped, so a repeated `merged` event opens nothing new.
- The Delivered commit retries its push like the task status job, since both push to `main`.
- After the fresh review:
  - The agent saves a document through `scripts/save-doc.sh doc-<n> <file>`, which passes the file's content to `backlog doc update`, so it needs neither a shell heredoc nor a direct edit of `backlog/docs/`. It may also run `backlog instructions`.
  - The doc-updates skill says the items were agreed in the task's pull request and the doc pull request's review is the sign-off, so the agent in CI applies them instead of waiting for a user; the docs skill says a task's doc changes use its own id, not `LUME-0`.
  - When the job fails after deciding there are docs to apply, it opens a draft pull request on `docs/<repo>-<pr>` with the items to apply by hand, so landing still waits for them.
  - Landing also refuses while a task status run is queued or in progress, so a docs job still running isn't missed.
  - The Delivered step runs only when some repo had the milestone's branch (`found` from `land-milestone.sh`).
  - The pull request push is `--force`, so a run that pushed but failed to open the pull request can be retried; a fresh app token is made after the agent, which has 30 minutes.
  - Only the section's first line is checked for "none".
- The workspace `CLAUDE.md` (outside every repo) now describes the doc-updates skill as applying a merged task's "Docs to update".
- The other repos' pull request templates still say "What this task changed in a document"; their wording is left to each repo.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-backlog/pull/11
<!-- SECTION:FINAL_SUMMARY:END -->
