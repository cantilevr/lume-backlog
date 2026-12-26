---
id: LUME-372
title: lume-backlog runs on backlog.md 2.x
status: Done
assignee: []
created_date: '2026-12-21T02:20:13Z'
updated_date: '2026-12-26T03:45:07Z'
field_updated_at:
  status: '2026-12-26T03:45:07.936Z'
  content: '2026-12-26T03:45:07.936Z'
labels:
  - lume-backlog
dependencies: []
type: chore
workflow_history:
  - at: '2026-12-26T03:45:07Z'
    from: In Review
    status: Done
    checked: {ac: [1, 2, 3, 4, 5], dod: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
backlog.md 2.0.0 came out on 2026-12-19, and "check tasks" installed whatever was newest, so it failed on main from then until it was pinned to 1.57.4 (commit 11240f8). `task-status.yml` and `land-milestone.yml` install 1.55.3, so lume-backlog now runs two versions, and locally 1.57.4 is used.

Moving to 2.x is more than a version bump. On its first run 2.x migrates the data: it drops `project:` from every task and adds its value as a label, removes `projects:` from `backlog/config.yml`, adds the repo names to `labels:` and sets `backlog_data_version`. `task list --json` then has no `project`, so `scripts/check-tasks.sh` reports "no project" for every task, and LUME-264 fails its integration-branch check. In CI, 2.x also reads tasks from the `origin/*` branches and reports every task ID as conflicting across branches.

What reads a task's project today: `scripts/check-tasks.sh`, the planning skill's fields table (`plugin/skills/planning/SKILL.md`) and README.md. Code repos install no backlog.md; they read tasks through lume-backlog.

How it works under 2.x:
- A task's repo is the label the migration gives it, such as `lume-api`. `scripts/check-tasks.sh` requires exactly one repo label, and tells lume-backlog's own tasks by it.
- A product's or app's label that only repeats the task's repo is dropped: `cellar` in lume-cellar, `console` in lume-console, `cli` in lume-cli, `site` in lume-site. It stays on any other repo's task (`cellar` on a lume-api or lume-console task). All of Console's work is then what is labelled `console` or `lume-console`.
- Every workflow pins the same exact version, and Renovate raises them together in one pull request, where "check tasks" runs. `renovate.json` matches only `--package <name>@<version>` today, so it learns `npm install --global backlog.md@<version>`. A local install is updated by hand.
- `check_active_branches` is `false` in `backlog/config.yml`. With it on, 2.x compares a workflow's shallow checkout with every other branch: a pull request that edits a task is checked against `main`'s copy of it, not its own, and while a branch from before the migration is open, `scripts/move-task.sh` fails on an ambiguous task ID. `fetch-depth: 0` stops both, but a check on `main` then reads other branches' unmerged edits. The cost of `false`: a new task's ID isn't checked against other branches.
- `backlog doc update` is gone; `backlog doc edit` takes the same `--content`. `scripts/mark-delivered.sh`, `scripts/save-doc.sh` and the docs skill use it. `backlog doc create` has no `-t <type>` any more, which the docs skill gives; the documents that have a type keep it.
- `backlog instructions` now prints guides for people; those for agents are under `backlog agent-instructions`. The planning skill and the tools `task-status.yml` allows its agent name the old one. The migration rewrites Backlog's own section of CLAUDE.md.

Tried on 2026-12-24 with 2.0.6, on a copy of lume-backlog and local remotes: the migration changes 376 files and a second run none. With the changes above, `move-task.sh`, `mark-delivered.sh` and `save-doc.sh` work, and a check that requires exactly one repo label passes on all 350 tasks and fails a task with none, with two or with no type. Not tried: the workflows on GitHub, and dropping the repeated labels.

Docs to update: README.md (a task's project), the planning skill (the fields table's Project and Labels, and `backlog instructions`), the docs skill (`backlog doc update` and `-t`), and doc-11 Workspace if it names a backlog.md version.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Every workflow in lume-backlog installs the same pinned 2.x version of backlog.md, and Renovate raises them together in one pull request
- [x] #2 The data in lume-backlog is migrated to 2.x and committed, so a local 2.x run changes no file, and no task carries a product's or app's label that only repeats its repo
- [x] #3 "check tasks" passes on main and on a pull request, and still fails a task that names no repo or more than one, has no type, or has the wrong number of acceptance criteria
- [x] #4 Moving a task's status, applying a task's docs and landing a milestone work as before under 2.x, also while a branch from before the migration is open
- [x] #5 CI reports no task as conflicting across branches, and a pull request that edits a task is checked on its own version of it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. Run backlog.md 2.0.6's own migration on the data and commit it alone, so the 376 generated changes are separate from the ones written by hand. Set `check_active_branches: false` in the same step.
2. Drop the label that only repeats the task's repo (`cellar` in lume-cellar, `console` in lume-console, `cli` in lume-cli, `site` in lume-site) with a one-off script, so the tasks keep their dates, and check with the CLI that nothing else in those tasks changed.
3. `scripts/check-tasks.sh`: exactly one repo label instead of a project, and lume-backlog's own tasks told by it. Try it on tasks with no repo, two repos, no type, and no or too many acceptance criteria.
4. `scripts/mark-delivered.sh` and `scripts/save-doc.sh`: `backlog doc edit`.
5. Workflows: install `backlog.md@2.0.6` everywhere, and allow the docs agent `backlog agent-instructions`. `renovate.json` learns `npm install --global <name>@<version>`; check what it extracts and groups.
6. Docs in this pull request: README.md, the planning and docs skills, CLAUDE.md, and doc-11 if it names a version.
7. Run the status, docs and landing scripts under 2.0.6 against a local remote, with a branch from before the migration open.
8. Before it is marked ready, bring the branch up to date with `main` and run the migration again for tasks that arrived meanwhile.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- 154 labels only repeated their task's repo (79 `console`, 42 `cellar`, 17 `cli`, 16 `site`). `backlog task edit --remove-label` sets the task's updated date, which 2.x's statistics take as a Done task's finish date: in a trial copy the median lead time went from 33 hours to 3 days. Agreed with the user: a one-off script removed just those lines, as an exception to changing tasks only through the CLI. It is not committed.
- Moving a task on `main` changes its `updated_date`, the line above the labels the migration rewrites, so a task that moves while this pull request is open conflicts with it. That includes LUME-372 itself when the pull request is marked ready.
- The first `backlog doc edit` of a document moves its `type:` line below its dates; the type is kept.
- `scripts/check-tasks.sh` also fails a label that only repeats the task's repo, so the 154 cannot come back; the README and the planning skill say it enforces these rules.
- After the merge, each machine's own install needs `npm install --global backlog.md@2.0.6`: 1.x does not know the migrated data's repo labels as projects.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-backlog/pull/116
<!-- SECTION:FINAL_SUMMARY:END -->
