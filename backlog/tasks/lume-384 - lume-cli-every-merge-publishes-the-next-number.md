---
id: LUME-384
title: 'lume-cli: every merge publishes the next number'
status: To Do
assignee: []
created_date: '2026-12-26T14:56:31Z'
labels:
  - lume-cli
dependencies:
  - LUME-381
type: chore
ordinal: 305000
workflow_history:
  - at: '2026-12-26T14:56:31Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
New:
- As lume-tokens (LUME-380): the number is one more than the highest 0.0.x on GitHub Packages, 0.0.1 first; publish with `--tag latest`, then tag `v<version>` through GitHub's API; a run releases only when its commit is still its integration branch's head and has no `v0.0.*` tag, and otherwise publishes nothing and succeeds. The check is made once, just before publishing; a version that was published is always tagged. When two merges come close together, the first may publish nothing: the second's version holds both.
- A rebuild takes only the branch.
- The admin client goes from 2.0.3 to 0.0.x. Write the sentence for each refusal code it adds (`request.too_many` at least): `test/errors.test.ts` fails without one. The sentence is shown to the user in the pull request.

Goes away: `version.yml`, `scripts/version.ts` (and `scripts` in `tsconfig.json`'s `include` if the folder is left empty), `.github/actions/version`; the manifest and admin client comparisons; the `major` input; GitHub releases and their files. The `oclif manifest` step before publishing stays, since the package ships it.

Until this branch lands, rebuild with `gh workflow run release.yml --ref chore/commit-hash-versions -f branch=chore/commit-hash-versions`.
With the user's approval, already given, Claude removes `version`, and nothing else, from the ruleset's required checks just before this pull request merges, and compares the ruleset before and after.

Integration branch: chore/commit-hash-versions

Docs to update: lume-cli `docs/conventions.md` (CI, The next version), `docs/patterns/testing.md` (oasdiff).
The pull request's own "Docs to update" says none: LUME-393 changes lume-backlog's documents.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A merge publishes the next 0.0.x and tags its commit, whatever changed
- [ ] #2 Installing lume-cli without naming a version gets the newest 0.0.x, and its commands work
- [ ] #3 Re-running an older release publishes nothing, and a rebuild asks only for the branch
- [ ] #4 A command refused for too many requests says so in its own sentence
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
