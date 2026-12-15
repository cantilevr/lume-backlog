---
id: LUME-215
title: Record each version in lume-infra
status: Done
assignee: []
created_date: '2026-12-15T00:43:41Z'
updated_date: '2026-12-15T16:01:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-212
type: chore
project: lume-cellar
ordinal: 173000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Shared catalogue, lume-cellar deploys, empty.

Built from doc-6 (Until staging exists) and lume-api's release workflow, which does the same for lume-api.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A merge into the integration branch, or a rebuild, commits its version to lume-infra's lume-cellar values on lume-infra's branch of the same name, as lume-bot
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from doc-6 (Until staging exists) and lume-api's `release.yml`, whose `record` job does the same for lume-api.

- `scripts/record-version.sh`, as lume-api's: commits `image.tag` in lume-infra's `environments/production/lume-cellar/values.yaml` on lume-infra's branch of the same name, creating that branch from `main` if it has none, under the task named in the title (`LUME-<n>: record lume-cellar <version>`), retrying the push if the branch moved.
- `release.yml`: the `release` job also outputs the version, the commit, the branch and the title (the pull request's title on a merge, the head commit's subject on a rebuild); a new `record` job, after it, takes a lume-bot token for lume-infra, commits as lume-bot and runs the script. A failed image build records nothing.
- `docs/conventions.md`, Deploys: the record step, and "nothing is written back to the repo" kept true of lume-cellar itself.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Never records an older version**, unlike lume-api's copy: if lume-infra's branch already records a later version (`sort -V`), the script exits 0 with nothing committed. That state is reachable when a run whose `record` failed is re-run ("Re-run failed jobs", as conventions.md suggests) after a later merge has already recorded: it would otherwise take production back. The comparison only applies when the recorded tag is a version, so a values file with no `image.tag` still fails loudly. lume-api's `scripts/record-version.sh` has the same hole; it's left for a draft, not this PR.
- **Exact ref, FETCH_HEAD:** the script asks lume-infra for `refs/heads/<branch>` exactly (as `rebuild-target.sh` does, since `ls-remote` matches by a ref's tail) and checks out `FETCH_HEAD`, so it doesn't depend on the clone's refspec. lume-api's uses `<branch>` and `origin/<branch>`.
- Tested in an ubuntu:24.04 container (GNU sed, yq) against a local lume-infra remote: a new branch; the same version again; a branch moved by someone else; no task in the title; no values file; an older version after a newer one; 0.1.10 after 0.1.9; a values file with no `image.tag`.
- actionlint reports `client-id` as unknown for `actions/create-github-app-token@v3`: its bundled metadata is stale, v3's `action.yml` has it, and lume-api's record job uses it.
- doc-6's Rebuilds table names recording only in lume-api's row; lume-cellar's says "Nothing" differs from a merge, and merges record ("Until staging exists"), so they agree. The wording could be clearer; not changed here.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/6
<!-- SECTION:FINAL_SUMMARY:END -->
