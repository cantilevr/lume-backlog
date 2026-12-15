---
id: LUME-223
title: The list of services
status: To Do
assignee: []
created_date: '2026-12-15T00:44:02Z'
updated_date: '2026-12-15T15:41:50Z'
labels:
  - site
milestone: m-3
dependencies:
  - LUME-221
  - LUME-257
  - LUME-258
type: feature
project: lume-site
ordinal: 181000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

Built from lume-site `pages/services.md`, `patterns/texts.md`. Designs: `#site-services`.

It lists only the services that receive personal data today: Hetzner, Cloudflare (Email Routing included), Resend, Grafana Cloud, Sentry, and Google, for the mailbox the contact forwards to. Each later milestone adds its own (Import adds OpenRouter).

Docs to update: doc-20, "Before the first customer": the list of services is done, at its addresses.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `/pt/services` and `/en/services` list each service that receives personal data today: what it receives and where, in each language
- [ ] #2 Each language's page has no `axe` violations
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
