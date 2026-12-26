---
id: doc-6
title: Development lifecycle
type: guide
created_date: '2026-11-20T12:31:00Z'
updated_date: '2026-12-26T01:17:00Z'
---
How work goes from a task to production, across every repo.

## One milestone at a time

One milestone is implemented at a time. While it is, the next one is prepared in `lume-backlog`: its
tasks refined, its designs and assets made, so implementation always starts from a milestone that is
ready.

## From task to production

```mermaid
flowchart LR
  task[Task branch<br/>lume-12/add-wines] -->|squash| int[Integration branch<br/>cellar/catalogue]
  int -->|version, build| staging[Staging]
  staging -->|land milestone| main[main in every repo]
  main -->|promote| prod[Production]
```

1. **Plan.** The milestone and its tasks are in `lume-backlog`. A task that needs another repo's change
   depends on that task (LUME-13 depends on LUME-12).
2. **Implement.** Every repo the milestone touches gets an integration branch from `main`, named after
   the milestone (`cellar/catalogue`). Each task is a branch from it (`lume-12/add-wines`) and a
   pull request back into it. CI must pass, and the pull request is squashed: one commit per task.
3. **Version.** Each task merge versions and builds the repo it changed (see Versions). Packages are
   published. A deployable's version is committed to `environments/staging/` in `lume-infra`, and Argo
   CD deploys it to staging. Console's staging is the Cloudflare Pages preview of its
   integration branch, served at `console.staging.lumeserve.com` so the session cookie reaches
   `api.staging.lumeserve.com`.
4. **Review on staging.** Staging is always `main` plus one integration branch and nothing else: the
   running milestone's, or a task's own while it is reviewed (see Tasks with no milestone). What is on it
   is tried as it will reach production.
5. **Land and promote.** The "land milestone" workflow fast-forwards every repo's `main` to its
   integration branch, then copies staging's versions into `environments/production/`. Argo CD deploys them.
   It refuses a branch whose head is not released (see Tasks with no milestone). For a milestone, it
   marks the deliverable Delivered, with the date, in its release document, unless it is told not to
   (`deliver` off), as for a milestone still running (see Until staging exists).

Production runs exactly the images staging ran: the same commits, the same SHAs, nothing rebuilt.
Configuration and data differ between the two; configuration differences are a diff between the two
environment folders.

## Tasks with no milestone

A code repo's task with no milestone (a chore, bug, docs or spike task) gets an integration branch of
its own from `main`, named after its type and what it does (`chore/renovate-own-packages`); the task's
description names it (`Integration branch: chore/renovate-own-packages`). Tasks that belong together
share it in every repo they touch, as a milestone's tasks share theirs. It goes through the same steps
as a milestone: each task is a branch from it and a pull request back into it, each merge versions and
builds, and the "land milestone" workflow, given the branch, fast-forwards `main` to it.

While it is reviewed, staging runs `main` plus that branch only, and the running milestone comes off
staging. Once it lands, the running milestone rebases onto the new `main`, its versions are rebuilt, and
staging deploys it again. Either kind of integration branch rebases onto `main` before it lands whenever
`main` has moved under it.

A rebase leaves the branch's latest release built from the code before it. Its versions are rebuilt by
running, by hand, the release workflow of each repo it rebased in (see Versions, Rebuilds). The "land
milestone" workflow refuses, naming each repo, a branch whose head is not released in a repo with a
release workflow: the head carries no `v*` tag, and not every commit back to its nearest tagged ancestor
merged with the `no-release` label.

## Task status

A task's status follows its pull request; nobody moves it by hand, except to Blocked. A code repo's
CI tells `lume-backlog` each stage of the task's pull request with a `repository_dispatch` event of
type `task-status`, whose payload names the task, the stage and the pull request:
`{"task": "LUME-<n>", "stage": "<stage>", "repo": "<repo>", "pr": <number>}`.

| Stage | Sent when | Status |
|---|---|---|
| `started` | The task's pull request opens as a draft | In Progress |
| `ready` | It is marked ready for review, or opens as a normal pull request | In Review |
| `merged` | It merges into its integration branch | Done, with its acceptance criteria and Definition of Done ticked, and its final summary linking the pull request |

Agents write a task's plan and implementation notes in its pull request's "Plan" and "Implementation
notes" sections. On every event, `lume-backlog`'s own workflow copies them into the task's
implementation plan and implementation notes, and commits as `lume-bot`, one event at a time:
`LUME-<n>: move to <status>`, or `LUME-<n>: update the plan and notes` when only they changed. An
event that changes nothing makes no commit. A task never moves back: an event for a stage behind the
task's status leaves the status as it is.

A task whose work is parked, waiting on something outside the task, is moved to Blocked by hand. Its
pull request stays a draft, and the task's implementation notes say what it waits for. Blocked ranks
with In Progress: `ready` and `merged` still move it on, `started` leaves it Blocked.

A repo sends the events with one file, `.github/workflows/report-task-status.yml`, which calls
`lume-backlog`'s reusable workflow on its pull requests:

```yaml
on:
  pull_request:
    types: [opened, ready_for_review, closed]
permissions: {}
jobs:
  send:
    uses: cantilevr/lume-backlog/.github/workflows/send-task-status.yml@main
    secrets: inherit
```

`lume-backlog`'s own file calls it as `./.github/workflows/send-task-status.yml`, so its pull requests
run the version they change.

A task branch is `lume-<n>/<what-it-does>`; its pull request's base is its integration branch: its
milestone's, or its own when it has no milestone (see Tasks with no milestone). That is any base other
than `main`, except in `lume-backlog`, where it is `main`.
A task updates its own repo's docs in its pull request. Agents never write to `lume-backlog` from a code
repo: what a task changes in `lume-backlog`'s documents goes in the "Docs to update" section of its pull
request, and is applied when it merges (see Doc updates). Squash commits take the pull
request's title only. Anything reading the board pulls `lume-backlog` first.

## lume-backlog's own tasks

A task in `lume-backlog` (its workflows, scripts and skills) has no integration branch: its branch
comes from `main` and its pull request goes back into `main`, since GitHub runs its workflows only from
there. It changes the documents it makes stale in its own pull request; any other change to a document is
a `LUME-0` commit agreed with the user.

## Doc updates

When a code repo's task pull request merges into its integration branch, `lume-backlog`'s task status
workflow applies its "Docs to update":

```mermaid
flowchart LR
  merged[Task pull request merged] --> docs{Docs to update}
  docs -->|none| stop[Nothing]
  docs -->|items| agent[Agent applies them]
  agent -->|files changed| pr[Pull request in lume-backlog]
  agent -->|nothing changed| comment[Comment on the task pull request]
  pr -->|the user merges| main[lume-backlog main]
```

The doc pull requests form one GitHub stack: each new one is based on the newest open one that no
other is based on, and joins its stack, or is based on `main` when none is open.

```mermaid
flowchart BT
  a[docs/lume-api-12] --> main[main]
  b[docs/lume-console-40] --> a
  c[docs/lume-api-13] --> b
```

1. It reads the section; "none" ends here.
2. An agent (Claude Code's GitHub Action, on the user's subscription token) applies it, following
   `plugin/skills/doc-updates/SKILL.md`.
3. The result is a pull request in `lume-backlog`, `LUME-<n>: apply the docs of <repo>#<pr>`, from the
   branch `docs/<repo>-<pr>`, on top of the stack. Its description lists what was applied, and asks
   about any item it could not settle, or that concerns another code repo's docs. If the agent fails, a
   draft pull request on the same branch, also on top of the stack, lists the items to apply by hand.
   When the agent changes no file, there is no pull request: its description, saying why each item
   already holds, goes on the task pull request as a comment.

Task status runs stack doc pull requests one at a time, oldest first. The user merges the stack from
the bottom, each pull request squashed, and GitHub rebases the ones above onto `main`.

The documents describe `main` plus every integration branch not yet landed. The "land milestone"
workflow refuses to land while a doc pull request is open, or while a task status run is still going,
so the next milestone starts on current documents. When CI cannot run the agent, the doc-updates skill applies the same items in a local
session with the user.

## Versions

Every repo uses semantic versions kept in git tags, computed by CI when a task merges into the
integration branch, or when an integration branch is rebuilt (below). Nothing is written back into the
repo. `lume-site` and `lume-console` also release when a pull request merges into `main`, not only into
an integration branch, so every version that reaches production has a release.

| Repo | How the bump is decided |
|---|---|
| `lume-api` | oasdiff: a breaking contract change is major, additions are minor, anything else is a patch |
| `lume-api-client`, `lume-api-admin-client` | Take `lume-api`'s version. Each is compared with its own latest published version, and published when a major or minor bump changes its part of the spec, when its own code changes (the mutator, the generator, the build), or when GitHub Packages has none yet |
| `lume-console`, `lume-cellar`, `lume-site` | A patch on every merge |
| `lume-cli` | The larger of two bumps, and at least a patch: the admin client's, when the pull request upgrades it (its `--json` output is the API's responses), and the command manifest's (a command or flag removed, renamed or made required is major; one added is minor). Both are compared with the release on the branch's own history (the nearest `v*` tag reachable from the commit being released), not the latest release, falling back to the latest with none reachable; the version number is still one bump above the repo's latest release |
| `lume-tokens` | A label on the pull request, required by CI (see below) |

Each release stores the files its next release is compared with (`openapi.json` and
`openapi-admin.json` for `lume-api`, one per client; the manifest for `lume-cli`) as assets on its GitHub
release, and CI shows the computed version on the pull request before it merges. Tags and releases are
`v<version>` (`v0.1.0`); images are tagged with the version and the commit SHA, and deploys carry both.

### First versions

A repo's first version is 0.1.0. With no earlier release there is nothing to compare, so the first
release only stores the file the next one is compared with. A client's first version is `lume-api`'s
version at the merge that first publishes it.

### Rebuilds

A rebuild is a repo's release workflow run by hand on an integration branch. It releases the branch's
head as a merge releases its merge commit, with the bump computed the same way against the repo's
latest release.

| Repo | What differs from a merge |
|---|---|
| `lume-api` | A computed major is refused unless the run's `major` input confirms it. The clients are published by the same rules, and the version is recorded on lume-infra's branch of the same name, under the task of the head commit's subject |
| `lume-console`, `lume-cellar`, `lume-site` | Nothing: a patch, as on every merge |
| `lume-cli` | The admin client's bump compares the branch's admin client with the release on the branch's own history (the nearest `v*` tag reachable from the head, falling back to the latest release with none reachable), as there is no pull request; the manifest's bump compares the same way. A computed major is refused unless the run's `major` input confirms it |
| `lume-tokens` | The run's required `bump` input (`patch`, `minor` or `major`) takes the place of the label |

- Its release note reads `Rebuild of <branch> at <short sha> (<bump>)`.
- It takes only an existing integration branch: never `main`, `refs/...`, a task branch
  (`lume-<n>/...`), a Renovate branch (`renovate/...`), a tag or a SHA.
- It refuses a head that is already released, one that carries a `v*` tag.

### lume-tokens labels

The public surface is every token: its name, its value, and the CSS variable and TypeScript name it's
published under.

| Label | When |
|---|---|
| `major` | A token is removed or renamed |
| `minor` | A token is added, or a value is changed on purpose |
| `patch` | A wrong value is fixed |
| `no-release` | Nothing published changes: CI, repo docs |

- When in doubt, take the larger label. An unneeded major costs an upgrade pull request; a breaking
  change shipped as minor breaks an app.
- Deprecate first: a `minor` deprecates, the apps move off it, a `major` removes it.

## Using another repo's change within a milestone

A task that needs a version published earlier in the same milestone installs it itself; Renovate only
watches `main`. Versions are public from the moment their task merges. If review later changes that
code, the fix is the next version; nothing is withdrawn.

## Until staging exists

Production is `main`, in every repo: Argo CD follows `lume-infra`'s `main`, Console's Cloudflare Pages
production branch is `lume-console`'s `main`, and Terraform applies only from `lume-infra`'s `main`.

- A task merge commits its deployable's version to `environments/production/` on `lume-infra`'s
  integration branch. It reaches production when that branch reaches `main`.
- While a milestone runs, you fast-forward each repo's `main` to its integration branch whenever enough
  of the milestone is worth seeing in production: the "land milestone" workflow with `deliver` off, which
  makes every check landing makes and leaves the release document as it is. Work goes on in the
  integration branch, and landing fast-forwards what is left, marking the deliverable Delivered.
- A task with no milestone lands from its own integration branch (see Tasks with no
  milestone); landing a branch again fast-forwards only what changed since.
