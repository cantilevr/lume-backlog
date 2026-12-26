---
id: LUME-393
title: Landing checks the commit
status: To Do
assignee: []
created_date: '2026-12-26T14:56:34Z'
labels:
  - lume-backlog
dependencies:
  - LUME-380
  - LUME-381
  - LUME-382
  - LUME-383
  - LUME-384
  - LUME-385
  - LUME-386
  - LUME-387
  - LUME-388
  - LUME-389
  - LUME-390
  - LUME-391
  - LUME-392
type: chore
ordinal: 314000
workflow_history:
  - at: '2026-12-26T14:56:34Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Branch from `main`, pull request into `main`. Merge it after LUME-380 to LUME-392 are merged and before `chore/commit-hash-versions` lands: today's script refuses lume-api and lume-cellar heads with no `v*` tag. From then on a branch released the old way is rebased and rebuilt before it lands. If `main` moves first, the branch is rebased and lume-tokens, lume-api, lume-cli and lume-cellar are rebuilt with `--ref`, as LUME-380, LUME-382, LUME-384 and LUME-385 say. From the first merge of any task on `chore/commit-hash-versions` until that branch lands, no other integration branch releases in any repo. LUME-378 and LUME-379 start after the landing.

New, in `scripts/land-milestone.sh`, only for a repo whose `main` would move:
- lume-api, lume-cellar: refuse unless `image.tag` in `environments/production/<repo>/values.yaml`, on lume-infra's branch of the same name (its `main` if there is none), is the head's full SHA.
- lume-tokens, lume-cli: refuse unless the head has a `v0.0.*` tag.
- Every other repo: nothing to check.

Goes away: the walk back through `no-release` commits, and the check for a release workflow.

Documents, in the same pull request. The Versions text below is agreed with the user; the rest is made to match it:
- doc-6: From task to production, Tasks with no milestone, Versions (First versions, Rebuilds and lume-tokens labels included), Using another repo's change, Until staging exists.
- doc-7: Commits, where `lume-bot` records a version; CI's oasdiff, label and manifest; Dependencies, where a major upgrade no longer marks a breaking lume package.
- README: "commits between two release tags".
- Skills: landing (`bump`, `major`, what is refused), task (the lume-tokens label).

doc-6's Versions section becomes, up to "Using another repo's change within a milestone":

**Versions**

What is deployed is named by its commit; what is published as a package has a number. CI sets both, and
nothing is written back into the repo.

| Repo | Named by | When |
|---|---|---|
| `lume-api`, `lume-cellar` | The commit's full SHA, as the image's tag | A merge into an integration branch |
| `lume-console`, `lume-site` | The commit's full SHA; Cloudflare Pages builds it | Every push |
| `lume-tokens`, `lume-cli` | The next number, tagged `v<version>` | A merge into an integration branch |
| `lume-api-client`, `lume-api-admin-client` | Each its own next number, tagged `api-client-v<version>` or `admin-client-v<version>` | A merge into an integration branch, when its spec file or its code changed since its newest tag |

- Numbers go 0.0.1, 0.0.2, 0.0.3: one more than the package's highest on GitHub Packages. A number says
  which is newer, never whether a change breaks: the app's checks say that when it upgrades.
- A run releases only when its commit is still the head of its integration branch. When two merges come
  close together, the second's release holds both.
- `lume-api`'s newest image is also tagged `latest`, which the apps' end-to-end tests run.
- Removing a token takes two steps: deprecate it, then remove it once no app uses it.

**Rebuilds**

A rebuild is a repo's release workflow run by hand on an integration branch. It releases the branch's
head as a merge releases its merge commit. `lume-console` and `lume-site` have none, as Cloudflare Pages
builds every commit pushed.

- It takes only an existing integration branch: never `main`, `refs/...`, a task branch
  (`lume-<n>/...`), a Renovate branch (`renovate/...`), a tag or a SHA.
- A head already released is not released again: the run says so and succeeds.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Landing refuses, naming the repo, a lume-api or lume-cellar head that lume-infra doesn't record
- [ ] #2 Landing refuses, naming the repo, a lume-tokens or lume-cli head with no 0.0.x tag
- [ ] #3 Console, the site, the designs and lume-infra land with no release
- [ ] #4 Landing a branch a second time passes
- [ ] #5 The documents and skills describe versions, rebuilds and landing as they now work
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
