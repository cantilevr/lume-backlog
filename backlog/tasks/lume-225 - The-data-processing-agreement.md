---
id: LUME-225
title: The data processing agreement
status: Done
assignee: []
created_date: '2026-12-15T00:44:13Z'
updated_date: '2026-12-15T18:17:00Z'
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
- [x] #1 `/pt/data-processing-agreement` and `/en/data-processing-agreement` set lume as processor of what customers hold about others, with the services it uses (linking the list), its security, and breaches told within 48 hours
- [x] #2 They say a new service is announced 30 days before it's used, and that the data is deleted or returned when the customer leaves
- [x] #3 The English page says the Portuguese text prevails, and each shows the date it last changed
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/data-processing-agreement.md`, `docs/patterns/texts.md`, `layout.md`, `testing.md`, doc-20, doc-5 (for the security facts), and the designs `#site-text`, `#site-text-en` and `#site-text-phone`, which the privacy policy already built.

1. **The text:** `src/content/legal/{pt,en}/data-processing-agreement.md`, with the same `updated` in both. `legalPaths` picks it up, so it's served at `/pt/data-processing-agreement` and `/en/data-processing-agreement` with no new code. An introduction says it's part of the terms of service and is accepted with them. Its `##` sections follow the page doc:
   - The parties.
   - What we process.
   - Confidentiality and security: a table of measures from doc-5.
   - Other services: the linked list, and the 30 days' notice with the right to end the contract (art. 28(2)).
   - Breaches: within 48 hours (art. 33(2)).
   - Helping the customer.
   - When the customer leaves.
   - Audits.
2. **Tests (Playwright):** `e2e/site.ts` adds both pages, so the shared checks cover them. A new `e2e/data-processing-agreement.spec.ts` checks, in each language, the sections' headings and the link to the list of services.
3. **Docs:** `pages/data-processing-agreement.md` gets the sections' names in both languages and its "Text" table (title, description), as the other texts have. `testing.md` names what's checked.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Agreed with the user:**
  - The description. EN: "How lume handles, as processor, the personal data its customers hold about their own customers and staff." PT: "Como o lume trata, como subcontratante, os dados pessoais que os seus clientes guardam sobre os seus próprios clientes e equipa."
  - **The privacy policy now links the agreement** from its introduction. `e2e/privacy.spec.ts` tests the link. Its `updated` is already 2026-12-15, today, so it stays.
  - **No claim that each service is bound to protect the data as lume does** (GDPR art. 28(4)). Nothing yet records a DPA with each service, and doc-20 says OpenRouter signs one only with enterprise customers. The sentence waits until each service's DPA is confirmed.
- **The security table says only what doc-5 holds:**
  - TLS 1.2 at least on every connection.
  - The server takes only two kinds of connection from outside: Cloudflare's tunnel, and the one used to administer it, which needs a key.
  - Backups are continuous (WAL, plus a nightly base backup), in R2's EU jurisdiction, kept 7 days.

  Nothing is said about encryption at rest.
- **Leaving:** the customer may ask for their data within 30 days of leaving. The data is deleted after those 30 days and gone from the backups within 7 more. This matches doc-20 ("offered as an export, then deleted after 30 days"), the privacy policy and the terms' page doc.
- **The GDPR's Portuguese terms:** subcontratante, responsável pelo tratamento, cifragem, autoridade de controlo, and the authority is "notificar" while the people affected are "comunicar". The articles are 28.º, and 32.º to 36.º, with all five named.
- **No link to the terms of service yet:** their page doesn't exist until LUME-226, and the link test needs every link to answer 200.
- **Review:** a fresh reviewer raised seven points; all are settled and fixed in the review commits:
  - An overstated security claim.
  - The leaving period was unclear.
  - The services sentence above.
  - The Portuguese GDPR terms.
  - Article 36 was missing.
  - One stray "you".
  - An ambiguous "its administration".
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-site/pull/8
<!-- SECTION:FINAL_SUMMARY:END -->
