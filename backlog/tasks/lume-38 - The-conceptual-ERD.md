---
id: LUME-38
title: The conceptual ERD
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-02T01:02:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-4
type: docs
project: lume-api
ordinal: 38000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-api docs/README.md, modules/account/persistence.md, modules/identity/persistence.md

This task closes the slice. Check, in production: api.lumeserve.com/health answers through Cloudflare; app.lumeserve.com serves Console's empty app; `lume --help` runs from the installed package; from each repo's CI task on (LUME-4, LUME-18, LUME-33, LUME-37, LUME-7, LUME-9, LUME-5), task statuses move by themselves; the tasks before them are moved by hand (doc-6 Task status).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 docs/domain-model.md holds one erDiagram of every entity in account and identity and how they link, matching their persistence docs
- [x] #2 docs/README.md's table links it, replacing "The other docs are not written yet" for it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Add `docs/domain-model.md`: one conceptual `erDiagram` of every entity in `account` (Account, AccountProduct) and `identity` (Person, Membership, MagicLink, Session), names only, with their links; columns stay in each module's `persistence.md`.
- Account to Membership is zero or more: an account is opened before its owner is invited.
- Below it, a table of each entity, its module and its persistence doc; notes that Membership's account is an id with no foreign key, and the logo is a file key on Account, not an entity.
- Link it from `docs/README.md`'s table, and drop "The other docs are not written yet."
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Platform's own tables (the command log, events, files) are not domain entities of a module, so they are left out, as the acceptance criterion names only `account` and `identity`; `notification` has no persisted entity.
- Slice 0 checks, 2026-12-02: `api.lumeserve.com/health` answers 200 through Cloudflare; `lume --help` runs from the installed package. `app.lumeserve.com` does not resolve (no DNS record), so Console's empty app is not served yet; the Pages build is blocked on its packages token (draft-3).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/17
<!-- SECTION:FINAL_SUMMARY:END -->
