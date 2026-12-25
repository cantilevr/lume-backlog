---
id: LUME-360
title: 'lume-infra: a pre-commit hook checks format, charts and secrets'
status: In Progress
assignee: []
created_date: '2026-12-21T03:10:23Z'
updated_date: '2026-12-25T19:03:00Z'
labels: []
dependencies: []
type: chore
project: lume-infra
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Locally, lume-infra runs only `.githooks/commit-msg` (commitlint). A formatting or lint slip is found by CI after the push, which costs a round trip and a fix-up commit. A `pre-commit` hook in `.githooks/`, which `core.hooksPath` already points at, catches it before the commit exists.

What CI checks that a hook could run: `terraform fmt` and `validate` (terraform.yml), `helm lint` and `helm template` of the apps and charts (charts.yml).

How it works, the same in every repo:
- A plain script, `.githooks/pre-commit`, like lume-backlog's. No hook tool.
- It checks the whole repo, with the commands CI runs, not only the staged files.
- It only refuses: it never changes or stages a file.

In lume-infra it runs:
- `terraform fmt -check -recursive`. `terraform validate` stays in CI, since it needs `terraform init`.
- `helm lint` and `helm template` of `apps/`, of each chart in `charts/` and of the upstream charts with production's values, on every commit, as charts.yml does. The upstream charts are fetched, so a commit needs the network; rendered in parallel they took 4 seconds on 2026-12-24.
- `scripts/check-sops.sh`, which CI runs too, so a `secrets.sops.yaml` that is not encrypted never gets into a commit.

Integration branch: chore/pre-commit-hooks

Docs to update: lume-infra `README.md`, the setup line on `core.hooksPath`, and `docs/conventions.md` where it lists the checks.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A commit with a staged Terraform file that terraform fmt would change is refused, and the message names the file
- [ ] #2 A commit that changes a chart, apps/ or an upstream chart's values so that it no longer lints or renders is refused
- [ ] #3 A commit with a secrets.sops.yaml that is not encrypted is refused, and the message names the file
- [ ] #4 A commit goes through when the whole repo passes, and the hook changes no file
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `scripts/check-charts.sh`: what `charts.yml` does today (lint and render `apps/`, render each upstream chart and lint and render each chart in `charts/` with production's values), run in parallel. `charts.yml` calls it, so the hook and CI can't drift, as both already can with `scripts/check-sops.sh`. It prints a failed check's output, under its name.
- `.githooks/pre-commit`: runs `terraform fmt -check -recursive`, `scripts/check-charts.sh` and `scripts/check-sops.sh` in parallel and refuses the commit if any fails.
- It checks the whole repo as the commit would hold it: the index, exported to a temporary folder that is removed after. Against the working tree, a file staged unformatted or unencrypted and then fixed without staging it again would pass, and be committed.
- `README.md`'s setup line and `docs/conventions.md` describe the hook.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
None yet.
<!-- SECTION:NOTES:END -->
