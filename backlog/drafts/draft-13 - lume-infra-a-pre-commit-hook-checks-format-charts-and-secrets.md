---
id: DRAFT-13
title: 'lume-infra: a pre-commit hook checks format, charts and secrets'
status: Draft
assignee: []
created_date: '2026-12-21T03:10:23Z'
updated_date: '2026-12-21T03:10:55Z'
labels: []
dependencies: []
type: chore
project: lume-infra
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Locally, lume-infra runs only `.githooks/commit-msg` (commitlint). A formatting or lint slip is found by CI after the push, which costs a round trip and a fix-up commit. A `pre-commit` hook in `.githooks/`, which `core.hooksPath` already points at, catches it before the commit exists.

What CI checks that a hook could run: `terraform fmt` and `validate` (terraform.yml), `helm lint` and `helm template` of the apps and charts (charts.yml).

Open questions (the same across repos, settle once):
- Plain script in `.githooks/pre-commit`, like lume-backlog's, or a tool (lefthook, lint-staged)?
- Only the staged files, or the whole repo?
- Refuse only, or fix (format) and re-stage?
- Should it also refuse a `*.sops.yaml` that is not encrypted? CI has no such check today, and a plaintext secret pushed to GitHub is leaked even if the next commit fixes it.
- Run `helm template` (which fetches the upstream charts, so needs the network) or only `helm lint`?

Not part of Cellar: Agents: to be planned into a milestone, or given an integration branch as a chore (doc-6, Tasks with no milestone).

Docs to update: lume-infra `README.md`, the setup line on `core.hooksPath`, and `docs/conventions.md` where it lists the checks.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A commit with a staged Terraform file that terraform fmt would change is refused, and the message names the file
- [ ] #2 A commit that changes a chart or apps/ so that it no longer lints or renders is refused
- [ ] #3 A commit whose staged files pass goes through
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
