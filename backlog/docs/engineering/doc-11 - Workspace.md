---
id: doc-11
title: Workspace
type: guide
created_date: '2026-11-20T14:12:00Z'
updated_date: '2026-11-20T14:12:00Z'
---
How lume's repos sit on disk and how agents work in them.

## Layout

Every repo is a sibling directory under `~/projects/cantilevr/lume/`:

```
~/projects/cantilevr/lume/
  CLAUDE.md          read by every session in every repo
  lume-backlog/
  lume-api/
  lume-backoffice/
  lume-cellar/
  lume-ui/
  lume-cli/
  lume-infra/
```

## Agents

- An agent runs inside the repo it changes, so that repo's `CLAUDE.md`, hooks and permissions apply. A
  task that touches two repos gets one session per repo.
- The parent `CLAUDE.md` says the docs are in `lume-backlog` and points to the `cantilevr` skills.
- The skills are in the `cantilevr` plugin, installed once at user scope, so every repo has them. Its
  source lives in `lume-backlog/plugin/`.
- Worktrees stay under `~/projects/cantilevr/lume/`, so the parent `CLAUDE.md` still applies. Claude
  Code's default, inside the repo, already does.
- The plugin loads on your machine, not in cloud sessions.
