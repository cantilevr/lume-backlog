---
id: LUME-278
title: 'lume-infra: comments only where the code says less'
status: Done
assignee: []
created_date: '2026-12-17T16:45:54Z'
updated_date: '2026-12-17T18:42:00Z'
labels: []
dependencies: []
type: chore
project: lume-infra
ordinal: 225000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/comments

Comments that narrate what the code does, where a value came from, or why a change was made drift from the code, and nothing checks them; that context belongs in the repo's docs or the pull request. doc-7 (Comments) says to write one only for what the code does not already say: a non-obvious constraint, a measured reason, a pointer to a doc. Agreed when planning: the rule holds for doc comments (TSDoc, KDoc) as for any other, so a doc comment that restates its name goes, and one that gives a unit, a constraint or a script's usage stays; review keeps it, not lint; a removed comment's content is dropped when it restates the code, and moves into the repo's docs when it holds a reason or constraint they lack. Generated code (jOOQ's classes, `gradlew`, `*.gen.*`) is left as it is.

lume-infra holds about 14 comment lines: the headers of `bootstrap/` and `scripts/` (how each is run, what it reads) and the note in `charts/lume-api/values.yaml`. Its conventions do not state the rule yet.

Not part of Cellar: Shared catalogue.

Built from doc-7 (Comments); lume-infra `bootstrap/`, `scripts/`, `charts/`, `terraform/`, `docs/conventions.md`.

Docs to update: none; the repo's own docs change in its pull request.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 No comment narrates what the code does, where a value came from, or a change's history, doc comments included; generated code is left as it is
- [x] #2 Each remaining comment says what the code cannot: a unit, a constraint, a reason, a pointer to a doc, a script's usage
- [x] #3 What a removed comment held that the docs lack, a reason or a constraint, is in the repo's docs
- [x] #4 The repo's conventions state when a comment is written, as doc-7 does
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Following doc-7 (Comments), review every comment in the repo. lume-infra has no generated code, so all of them are in scope.

- `scripts/check-sops.sh`: remove the header lines that describe what the check does, since `docs/conventions.md` (Rules) already states it. Keep the usage line.
- `bootstrap/make-api-secrets.sh`: keep the usage and the environment variables it reads. Remove "stores the admin key only as its SHA-256", since `docs/README.md` (Secrets) already says it.
- `bootstrap/apply.sh` and `bootstrap/make-repo-secret.sh`: keep them. They give usage and point to the One-time steps.
- `charts/lume-api/values.yaml`: keep the pointer to lume-api's `docs/configuration.md`. Remove how the chart turns a name into Spring's environment variable, since `docs/README.md` (lume-api's configuration) already says it.
- Keep the other comments. Each one gives a constraint or a reason the code does not show: the read-only image and Next.js's cache, `$values`-only source, the 65536-character comment limit, the public SSH key, pnpm's tokens, the proxied `www` record, Sentry's imported alerts and the monitor read at apply.
- `docs/conventions.md`: add the rule to Rules, enforced by review, worded as in doc-7.

No removed comment holds a reason or constraint the docs lack, so nothing moves into the docs.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Branched from and merging into `cellar/shared-catalogue`, as the user asked, instead of the `chore/comments` the task names (see Docs to update).
- Found in review: the conventions row first left out doc-7's "no doc block added for its own sake". It now includes it, in doc-7's order.
- `scripts/check-sops.sh`'s usage line is now written as `scripts/check-sops.sh [file ...]: ...`, the same form as the `bootstrap/` headers.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/47
<!-- SECTION:FINAL_SUMMARY:END -->
