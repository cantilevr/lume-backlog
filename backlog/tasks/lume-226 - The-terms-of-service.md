---
id: LUME-226
title: The terms of service
status: Done
assignee: []
created_date: '2026-12-15T00:44:16Z'
updated_date: '2026-12-15T18:30:00Z'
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
- [x] #1 `/pt/terms` and `/en/terms` say what lume provides and the customer's obligations: lawful content, alcohol never sold to minors (Decree-Law 50/2013), and the Advertising Code's rules on alcohol (article 17)
- [x] #2 They say lume's liability; how an account ends: closed and its data returned on request within 30 days, then deleted 30 days after closing; and the law that applies
- [x] #3 They link the privacy policy and the DPA; the English page says the Portuguese text prevails, and each shows the date it last changed
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/terms.md`, `docs/patterns/texts.md`, `layout.md`, `testing.md`, doc-20, and the designs `#site-text`, `#site-text-en` and `#site-text-phone`, which the privacy policy already built.

1. **The text:** `src/content/legal/{pt,en}/terms.md`, with the same `updated` in both. `legalPaths` picks it up, so it's served at `/pt/terms` and `/en/terms` with no new code. An introduction says who the terms bind, that using lume accepts them, and that Console's sign-in links them. Its `##` sections follow the page doc:
   - Who we are.
   - Who may use lume.
   - What we provide.
   - The customer's obligations.
   - Personal data.
   - Liability.
   - Ending the contract.
   - Changes.
   - The law that applies.

   The party is "the customer" / "o cliente", as in the data processing agreement, which is part of the terms.
2. **Tests (Playwright):** `e2e/site.ts` adds both pages, so the shared checks cover them (date, the note that the Portuguese text prevails, links, language links, headers, axe). A new `e2e/terms.spec.ts` checks, in each language, the sections' headings and the links to the privacy policy and the data processing agreement.
3. **Docs:** `pages/terms.md` gets the sections' names in both languages and its "Text" table (title, description), as the other texts have. It also gets the two changes agreed below. `testing.md` names what's checked.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Agreed with the user:**
  - "What we provide" names the products turned on for the account, such as Cellar, each by what it does, with no link. The page doc said "as each product's page describes", but no such page exists.
  - lume may end the contract if the customer breaks these terms, telling them by email. The account then closes on the same terms as when the customer leaves.
- **The description is mine, for your review.** EN: "The contract between lume and each business or sole trader that uses it." PT: "O contrato entre o lume e cada empresa ou empresário em nome individual que o usa."
- **Sole traders are named alongside businesses** in both languages. In Portuguese, "empresa" alone may read as companies only, and the privacy policy already counts sole traders among customers.
- **Deletion on closing** says what the DPA says: gone from backups within 7 days more, keeping only what the law requires. The two texts are one contract.
- **Decree-Law 50/2013** is cited "as amended" ("na sua redação atual"). The age of 18 came with Decree-Law 106/2015.
- **Liability's exception** is written generally ("where the law doesn't allow liability to be limited"), with no examples such as wilful misconduct.
- **The DPA and the privacy policy don't link the terms yet.** That's outside this task's outcome, so I offered it as a draft rather than doing it here.
- **Review:** a fresh reviewer raised eight points, then five more on the fixes. All are settled:
  - The empty first commit: the reviewer conceded, since the task process requires it.
  - The rest are fixed in the review commits: deletion matching the DPA, Portuguese wording, sole traders, the Changes sentence, and the contact test.

### Open, for you and the lawyer

- **The court.** The terms send disputes to "the courts of the provider's domicile", as the task says. A natural person's address isn't published, so a customer can't tell from the terms which court that is. Naming the comarca (court district) may be needed for the clause to hold (Civil Procedure Code art. 95; Decree-Law 446/85 art. 19(g)).
- **Changes during the 30 days.** Nothing says whether the page shows the new terms as soon as the email goes out, or only on the day they apply. If it shows them early, the page and its `updated` date show terms that don't bind yet.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-site/pull/9
<!-- SECTION:FINAL_SUMMARY:END -->
