---
id: LUME-243
title: 'Shared link: each product''s link'
status: In Progress
assignee: []
created_date: '2026-12-15T00:45:02Z'
updated_date: '2026-12-16T13:12:00Z'
labels:
  - cellar
  - console
milestone: m-3
dependencies:
  - LUME-231
  - LUME-242
type: feature
project: lume-console
ordinal: 201000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 5 of Cellar: Shared catalogue, Console points to the shared link.

Built from lume-console `pages/shared-link.md` (the product lines, `noWhatsappLinkEarly`), `patterns/features.md` (`linkLine`: `ComponentType<{ link: string; hasWhatsapp: boolean; asValue: boolean }>`). Designs: `#shared-link`, `#shared-link-read-only`, `#shared-link-no-whatsapp`, `#shared-link-cellar-off`.

Docs to update: doc-4, "Where it's used": Console's shared link.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Once there's an address, the page shows a line per product that's on; Cellar's is the link, with Copy and Open
- [ ] #2 Without `account:address:claim`, the links show as values
- [ ] #3 Without WhatsApp, Cellar's line warns "Buyers can browse, but can't contact you until you add your WhatsApp.", with "Add WhatsApp"; with Cellar off, there's no Cellar line
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `pages/shared-link.md` (the product lines, `noWhatsappLinkEarly`) and `patterns/features.md` (`linkLine`); designs `#shared-link`, `#shared-link-read-only`, `#shared-link-no-whatsapp`, `#shared-link-cellar-off`.

- `account`: `HomeModule` gets `linkLine?: ComponentType<{ link: string; hasWhatsapp: boolean; asValue: boolean }>`. `SharedLinkPage` takes `modules`. Once the account has a saved address, under the form or the values, it draws each `linkLine` of a module you have (`hasModule`, as the home does), with `link` `https://cellar.lumeserve.com/<address>`, `hasWhatsapp` from the account's `whatsapp`, and `asValue` without `account:address:claim`.
- The Shared link route passes `modules`, as Languages does; `app/modules.ts` gives Cellar's `linkLine: CellarLinkLine`.
- `cellar`: `CellarLinkLine`, a bordered box as the design draws it: "Cellar" and the link without its scheme, with Copy (it says "Copied" for 2 seconds, as `CopyableId` does) and Open (a new tab), or, `asValue`, with no buttons. Without WhatsApp, an alert below it says `noWhatsappLinkEarly`, with "Add WhatsApp" to `settings/details`, hidden without `account:details:change` (as Wines does, and the access pattern's "hidden, never disabled"). Its keys (`copy`, `copied`, `open`, `addWhatsapp`, `noWhatsappLinkEarly`) are in `cellar`'s locales, since `account` never knows a product's text.
- With Cellar off, no Cellar line; the address can still be set (the form doesn't change).
- Tests: the page (no lines without an address; a line once there's one, and once it's claimed; `asValue` without `account:address:claim`; no line with Cellar off; axe); `CellarLinkLine` (the link, Copy writes it and says Copied, Open in a new tab, as a value with no buttons, the warning with and without Add WhatsApp).
- Docs: `shared-link.md` (where the keys live, Add WhatsApp without `account:details:change`), `features.md` (`HomeModule`'s `linkLine` in the code).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `#shared-link-read-only` still draws Copy and Open on the Cellar line; the page doc, `features.md` and AC #2 say the link shows as a value, so it does.
<!-- SECTION:NOTES:END -->
