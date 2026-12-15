---
id: LUME-226
title: The terms of service
status: To Do
assignee: []
created_date: '2026-12-15T00:44:16Z'
labels:
  - site
milestone: m-3
dependencies:
  - LUME-224
  - LUME-225
type: feature
project: lume-site
ordinal: 184000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

Built from lume-site `pages/terms.md`, `patterns/texts.md`, doc-20. Designs: `#site-text`.

The terms bind businesses only; a customer accepts them by using lume, with the terms linked at sign-in, and the DPA is part of them by reference. Changes are emailed 30 days ahead. Liability is capped at what the customer paid in the last 12 months, except where the law forbids a cap. Portuguese law and the courts of the provider's domicile. Export and closing the account aren't built, so both are on request by email to the contact.

Docs to update: doc-20, "Before the first customer": the terms are done, at their addresses.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `/pt/terms` and `/en/terms` say what lume provides and the customer's obligations: lawful content, alcohol never sold to minors (Decree-Law 50/2013), and the Advertising Code's rules on alcohol (article 17)
- [ ] #2 They say lume's liability; how an account ends: closed and its data returned on request within 30 days, then deleted 30 days after closing; and the law that applies
- [ ] #3 They link the privacy policy and the DPA; the English page says the Portuguese text prevails, and each shows the date it last changed
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
