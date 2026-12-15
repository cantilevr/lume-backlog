---
id: LUME-219
title: lume's contact address
status: To Do
assignee: []
created_date: '2026-12-15T00:43:52Z'
labels:
  - site
milestone: m-3
dependencies:
  - LUME-207
type: chore
project: lume-infra
ordinal: 177000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

Built from lume-site `patterns/texts.md` (the provider's identity) and doc-20 (Open: the company): the contact is `privacidade@lumeserve.com` until the company exists.

Docs to update: doc-5, the Email row; doc-20's services table (Cloudflare Email Routing, and the mailbox it forwards to).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Mail to `privacidade@lumeserve.com` reaches your inbox once you verify the destination: Cloudflare Email Routing, in Terraform, with its destination read from the `ALERT_EMAIL` secret
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
