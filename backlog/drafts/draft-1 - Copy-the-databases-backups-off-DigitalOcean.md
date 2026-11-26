---
id: DRAFT-1
title: Copy the database's backups off DigitalOcean
status: Draft
assignee: []
created_date: '2026-11-26T23:23:00Z'
labels: []
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
DigitalOcean's managed Postgres keeps 7 days of backups, as doc-20 requires, but in the same account as the database: losing the account loses both. A nightly dump copied to an R2 bucket, deleted after 7 days by a lifecycle rule, keeps a copy elsewhere within the same retention. Wanted before the first sale, in stage 1.
<!-- SECTION:DESCRIPTION:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
