---
id: LUME-224
title: The privacy policy
status: Done
assignee: []
created_date: '2026-12-15T00:44:05Z'
updated_date: '2026-12-15T17:59:00Z'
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
- [x] #1 `/pt/privacy` and `/en/privacy` say who lume is and how to reach it; what it holds about customers and buyers, why, for how long, which services (linking the list) and where; each right and how to use it
- [x] #2 It lists what's kept on the device, each needing no consent: the session cookie, on lumeserve.com's addresses; Console's sidebar cookie, its last account and language; `lume_lang`, for 6 months, set only when a buyer picks a language; and the catalogue's place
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
Built from `docs/pages/privacy.md`, `docs/patterns/texts.md`, `layout.md`, `testing.md`, doc-20, and the designs `#site-text`, `#site-text-en` and `#site-text-phone`.

1. **The provider, in one place:** `src/provider.ts` holds the provider's name, NIF, postal address and contact address (`privacidade@lumeserve.com`, doc-20). The values come from the user and are never guessed. A remark plugin, `src/content/provider.ts`, replaces `{provider.<field>}` in a text's words and link addresses, and fails the build on an unknown field. `astro.config.ts` runs it through `unified()`.
2. **The text:** `src/content/legal/{pt,en}/privacy.md`, with the same `updated` in both. Its sections follow the page doc:
   - Who we are.
   - What we hold, and why: a table with each item's purpose and legal basis.
   - How long.
   - Who receives it, linking `[list of services](services)`.
   - What's kept on your device: a table.
   - Your rights.
   - Changes.

   The device table comes from the code:
   - `lume_session`: 30 days from last use, set for `lumeserve.com` and its subdomains.
   - `sidebar_state`: 7 days.
   - `lume.lastAccount` and `lume.language`, in the browser's storage.
   - `lume_lang`: 6 months, only when the buyer picks a language.
   - The catalogue's place, in the tab's storage.
3. **Tests (Playwright):** `e2e/site.ts` adds both privacy pages, so the existing checks cover them: pages open, links answer 200, headers and CSP, `axe` on phone and desktop, and the head. A new `e2e/privacy.spec.ts` covers each language:
   - The sections' headings.
   - The contact's `mailto:` and the link to the list of services in the same language.
   - The device table's rows.
   - The date.
   - The translation note, in English only.
4. **Docs:** `pages/privacy.md`, `patterns/texts.md` and `patterns/layout.md` follow the code, along with `testing.md`, which names the privacy policy's table.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **The provider is its name and contact only**, agreed with the user. A natural person's NIF and postal address aren't published; they join `src/provider.ts` once lume's company exists. `texts.md` says so.
- **Buyers' IP address and browser** are kept only in Cloudflare's own retention, never in lume's logs or error reports. This is the page doc's wording, agreed with the user over doc-20's "and the logs' own retention", which is listed under Docs to update.
- **The provider plugin** fills `{provider.<field>}` in a text's words and in its links' addresses (`mailto:{provider.contact}`). It fails the build on a field the provider doesn't have, which was checked by hand.
- **The device table's names come from the code:**
  - lume-api's `lume_session`: `Domain=.lumeserve.com`, and 30 days from last use (`Session.LIFETIME`).
  - lume-console's `sidebar_state`: 7 days.
  - lume-console's `lume.lastAccount` and `lume.language`, in localStorage.
  - `lume_lang` is LUME-246's.
  - The catalogue's place is LUME-250's, so it's described without a key name.
- **Not linked yet:** the data processing agreement is named but not linked until its page exists, because the link test needs every link to answer 200. The CNPD is named without a link for the same reason.
- **Your rights is a table**, Right and What you can ask, because the design has no list style and `texts.md` prefers a table for anything with structure.
- **`TextBody`** now styles a text's `h2` as the design draws it (`text-lg`, semibold) and its links (inherited colour, underline offset 4px).
- **Legal bases in the draft:** customers' data rests on performing the contract, and buyers' IP address on lume's legitimate interest. The text is for the user to review, and for the lawyer before the first paying customer.
- **Review, agreed with the user:**
  - No "Google account": lume has no Google sign-in until Console 7.
  - A row for mail sent to the contact address.
  - No row for people a customer invites, though the user first agreed to one: today the only invitation is lume's own, which opens an account for its owner. Customers invite their team from the Team release, and that data is the customer's, as processor.
  - One sentence on what's required, and on there being no automated decisions (art. 13(2)(e) and (f)).
- **`lume.lastAccount`** lasts until you sign out or clear it, as Console removes it on sign-out. `lume_lang` is one cookie for every catalogue on `cellar.lumeserve.com`.
- **Shared tests:** the date and the translation note are checked once for every text (`pages.spec.ts`, over `site.ts`'s `texts`), not per text.
- **Astro caches a rendered text** until its file changes, and the provider's values don't count as a change. A new provider therefore needs a new `updated` in every text, which `texts.md` says. CI and deploys build clean.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-site/pull/7
<!-- SECTION:FINAL_SUMMARY:END -->
