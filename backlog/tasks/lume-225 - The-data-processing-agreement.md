---
id: LUME-225
title: The data processing agreement
status: In Progress
assignee: []
created_date: '2026-12-15T00:44:13Z'
updated_date: '2026-12-15T18:07:00Z'
labels:
  - site
milestone: m-3
dependencies:
  - LUME-219
  - LUME-223
type: feature
project: lume-site
ordinal: 183000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

Built from lume-site `pages/data-processing-agreement.md`, `patterns/texts.md`, doc-20. Designs: `#site-text`.

A breach is told to the customer within 48 hours of lume learning of it (GDPR art. 33(2)). A new service is announced by email 30 days before it's used, and the customer may end the contract if they object (art. 28(2)).

Docs to update: doc-20, "Before the first customer": the DPA is done, at its addresses.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `/pt/data-processing-agreement` and `/en/data-processing-agreement` set lume as processor of what customers hold about others, with the services it uses (linking the list), its security, and breaches told within 48 hours
- [ ] #2 They say a new service is announced 30 days before it's used, and that the data is deleted or returned when the customer leaves
- [ ] #3 The English page says the Portuguese text prevails, and each shows the date it last changed
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/data-processing-agreement.md`, `docs/patterns/texts.md`, `layout.md`, `testing.md`, doc-20, doc-5 (for the security facts), and the designs `#site-text`, `#site-text-en` and `#site-text-phone`, which the privacy policy already built.

1. **The text:** `src/content/legal/{pt,en}/data-processing-agreement.md`, with the same `updated` in both. `legalPaths` picks it up, so it's served at `/pt/data-processing-agreement` and `/en/data-processing-agreement` with no new code. An introduction says it's part of the terms of service and is accepted with them. Its `##` sections follow the page doc:
   - The parties: the customer is the controller, and lume (`{provider.name}`) is the processor.
   - What we process: only what the customer's products hold, only to provide them, and on the customer's instructions, which are the products' own behaviour.
   - Confidentiality and security: who at lume can reach the data, and how it's protected. From doc-5: TLS on every connection, nothing in the server reachable from outside except through a key, and backups in R2's EU jurisdiction, kept 7 days.
   - Other services: `[list of services](services)`. A new service is emailed 30 days before it's used, and a customer who objects may end the contract (art. 28(2)).
   - Breaches: told to the customer within 48 hours of lume learning of one (art. 33(2)).
   - Helping you: with the rights of the people whose data it is, and with arts. 32 to 36.
   - Leaving: the data is returned on request within 30 days, then deleted, keeping only what the law makes lume keep.
   - Audits: the information you need to show compliance, on request.
2. **Tests (Playwright):** `e2e/site.ts` adds both pages, so the shared checks cover them: they open, links answer 200, the language links work, the date shows, the translation note appears in English only, the headers and CSP are checked, `axe` passes on a phone and a desktop, and the head is checked. A new `e2e/data-processing-agreement.spec.ts` checks, in each language, the sections' headings and that the link to the list of services reaches it in the same language.
3. **Docs:** `pages/data-processing-agreement.md` gets its "Text" table (title, description), as the other texts have. `testing.md` names the agreement's sections as content to check.
<!-- SECTION:PLAN:END -->
