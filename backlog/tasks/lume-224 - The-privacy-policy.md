---
id: LUME-224
title: The privacy policy
status: To Do
assignee: []
created_date: '2026-12-15T00:44:05Z'
labels:
  - site
milestone: m-3
dependencies:
  - LUME-219
  - LUME-223
type: feature
project: lume-site
ordinal: 182000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

Built from lume-site `pages/privacy.md`, `patterns/texts.md` (the provider's identity in `src/provider.ts`, its values given by you), doc-20. Designs: `#site-text`.

The session cookie is set on `.lumeserve.com`, so it reaches lume-cellar and the site too (Console and the API share it); lume-cellar keeps cookies out of its logs and Sentry. Claude drafts the text and you review it in the PR; the legal review stays before the first paying customer.

Docs to update: doc-20, "Before the first customer": the privacy policy is done, at its addresses; its Cookies section.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `/pt/privacy` and `/en/privacy` say who lume is and how to reach it; what it holds about customers and buyers, why, for how long, which services (linking the list) and where; each right and how to use it
- [ ] #2 It lists what's kept on the device, each needing no consent: the session cookie, on lumeserve.com's addresses; Console's sidebar cookie, its last account and language; `lume_lang`, for 6 months, set only when a buyer picks a language; and the catalogue's place
- [ ] #3 The English page says the Portuguese text prevails, and each shows the date it last changed
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
