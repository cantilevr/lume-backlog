---
id: doc-11
title: Workspace
type: guide
created_date: '2026-11-20T14:12:00Z'
updated_date: '2026-12-23T20:47:51Z'
---
How lume's repos sit on disk and how agents work in them.

## Layout

Every repo is a sibling directory under `~/projects/cantilevr/lume/`:

```
~/projects/cantilevr/lume/
  CLAUDE.md          read by every session in every repo
  lume-backlog/
  lume-api/
  lume-console/
  lume-cellar/
  lume-site/
  lume-tokens/
  lume-cli/
  lume-designs/
  lume-brand/
  lume-infra/
```

## Agents

- An agent runs inside the repo it changes, so that repo's `CLAUDE.md`, hooks and permissions apply. A
  task that touches two repos gets one session per repo.
- The parent `CLAUDE.md` says the docs are in `lume-backlog` and points to the `cantilevr` skills.
- The skills are in the `cantilevr` plugin, whose source is `lume-backlog/plugin/`. Each lume repo
  enables it in its committed `.claude/settings.json`, so other projects never see it. It loads in place
  from the `lume-backlog` checkout, so a changed skill applies from the next session (or
  `/reload-plugins`), with no version bump.
- Worktrees stay under `~/projects/cantilevr/lume/`, so the parent `CLAUDE.md` still applies. Claude
  Code's default, inside the repo, already does.
- It works in the terminal, the desktop app and VS Code on this machine. Cloud sessions load no plugins,
  so lume's agent workflow is local.

## Setup

Once per machine, add `lume-backlog` as a local marketplace. This makes the plugin available and turns
nothing on:

```
claude plugin marketplace add ~/projects/cantilevr/lume/lume-backlog
```

Once per repo, enable the plugin for that repo, and commit the `.claude/settings.json` it writes:

```
claude plugin install cantilevr@cantilevr --scope project
```

A repo's settings apply once you trust the folder, the first time Claude Code opens it.
