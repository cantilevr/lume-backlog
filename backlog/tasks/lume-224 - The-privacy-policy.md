---
id: LUME-224
title: The privacy policy
status: In Progress
assignee: []
created_date: '2026-12-15T00:44:05Z'
updated_date: '2026-12-15T16:05:00Z'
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
