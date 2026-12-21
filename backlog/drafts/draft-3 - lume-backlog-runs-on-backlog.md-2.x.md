---
id: DRAFT-3
title: lume-backlog runs on backlog.md 2.x
status: Draft
assignee: []
created_date: '2026-12-21T02:20:13Z'
labels: []
dependencies: []
type: chore
project: lume-backlog
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
backlog.md 2.0.0 came out on 2026-12-19, and "check tasks" installed whatever was newest, so it failed on main from then until it was pinned to 1.57.4 (commit 11240f8). `task-status.yml` and `land-milestone.yml` install 1.55.3, so lume-backlog now runs two versions, and locally 1.57.4 is used.

Moving to 2.x is more than a version bump. On its first run 2.x migrates the data: it drops `project:` from every task and adds its value as a label, removes `projects:` from `backlog/config.yml`, adds the repo names to `labels:` and sets `backlog_data_version`. `task list --json` then has no `project`, so `scripts/check-tasks.sh` reports "no project" for every task, and LUME-264 fails its integration-branch check. In CI, 2.x also reads tasks from the `origin/*` branches and reports every task ID as conflicting across branches.

What reads a task's project today: `scripts/check-tasks.sh`, the planning skill's fields table (`plugin/skills/planning/SKILL.md`) and README.md. Code repos install no backlog.md; they read tasks through lume-backlog.

Open questions:
- Under 2.x, is a task's repo a label named after it (what the migration does), or kept some other way?
- Does every workflow pin one exact 2.x version, and how is a newer one taken up?

Docs to update: README.md (a task's project), the planning skill's fields table, and doc-11 Workspace if it names a backlog.md version.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every workflow in lume-backlog installs the same pinned 2.x version of backlog.md
- [ ] #2 The data in lume-backlog is migrated to 2.x and committed, so a local 2.x run changes no file
- [ ] #3 "check tasks" passes on main and on a pull request, and still fails a task that names no repo, has no type, or has the wrong number of acceptance criteria
- [ ] #4 Moving a task's status and landing a milestone work as before under 2.x
- [ ] #5 CI reports no task as conflicting across branches
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
