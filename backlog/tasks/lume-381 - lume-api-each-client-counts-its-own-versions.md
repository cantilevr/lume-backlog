---
id: LUME-381
title: 'lume-api: each client counts its own versions'
status: To Do
assignee: []
created_date: '2026-12-26T14:56:30Z'
labels:
  - lume-api
dependencies: []
type: chore
ordinal: 302000
workflow_history:
  - at: '2026-12-26T14:56:30Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Today the clients take lume-api's version, which goes away in LUME-382.

New:
- Each client has its own number, one more than its highest 0.0.x on GitHub Packages (0.0.1 first), and its own tag, `api-client-v<version>` or `admin-client-v<version>`.
- A client is published when it has no tag of its own yet, or when `git diff` from its newest tag shows a change in its spec file (`openapi.json`, `openapi-admin.json`) or its code (the paths `scripts/clients.sh` lists today).
- Publish with `--tag latest`, then tag through GitHub's API, only when the commit is still the head of its integration branch. The check is made once, just before publishing; a version that was published is always tagged. When two merges come close together, the first may publish nothing: the second's version holds both.

Goes away: oasdiff, `x-held-outside-accounts` and the release's spec files in `scripts/clients.sh`; the `version` input of `.github/actions/clients`; what `version.yml`'s comment says about clients.

From the first merge of any task on `chore/commit-hash-versions` until that branch lands, no other integration branch releases in any repo. LUME-378 and LUME-379 start after the landing.

Integration branch: chore/commit-hash-versions

Docs to update: lume-api `docs/modules/platform/web/openapi.md`, Publishing.
The pull request's own "Docs to update" says none: LUME-393 changes lume-backlog's documents.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A merge that changes one client's spec or code publishes that client at its own next 0.0.x, and not the other
- [ ] #2 A merge that changes neither publishes no client
- [ ] #3 Installing a client without naming a version gets its newest 0.0.x
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
