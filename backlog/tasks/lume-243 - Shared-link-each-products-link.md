---
id: LUME-243
title: 'Shared link: each product''s link'
status: Done
assignee: []
created_date: '2026-12-15T00:45:02Z'
updated_date: '2026-12-16T13:25:00Z'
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
- [x] #1 Once there's an address, the page shows a line per product that's on; Cellar's is the link, with Copy and Open
- [x] #2 Without `account:address:claim`, the links show as values
- [x] #3 Without WhatsApp, Cellar's line warns "Buyers can browse, but can't contact you until you add your WhatsApp.", with "Add WhatsApp"; with Cellar off, there's no Cellar line
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `pages/shared-link.md` (the product lines, `noWhatsappLinkEarly`) and `patterns/features.md` (`linkLine`); designs `#shared-link`, `#shared-link-read-only`, `#shared-link-no-whatsapp`, `#shared-link-cellar-off`.

- `account`: `HomeModule` gets `linkLine?: ComponentType<{ link: string; hasWhatsapp: boolean; asValue: boolean }>`. `SharedLinkPage` takes `modules`. Once the account has a saved address, under the form or the values, it draws each `linkLine` of a module you have (`hasModule`, as the home does), with `link` `https://cellar.lumeserve.com/<address>`, `hasWhatsapp` from the account's `whatsapp`, and `asValue` without `account:address:claim`.
- The Shared link route passes `modules`, as Languages does; `app/modules.ts` gives Cellar's `linkLine: CellarLinkLine`.
- `ui/`: `LinkRow`, a bordered row as the design draws it: a name and the link without its scheme, with Copy (it says "Copied" for 2 seconds) and Open (a new tab) when given their labels, and an optional notice under them with its action. The copy timer moves from `CopyableId` into `useCopied`, shared by both.
- `cellar`: `CellarLinkLine`, a `LinkRow` named "Cellar", with no actions when `asValue`. Without WhatsApp, its notice says `noWhatsappLinkEarly`, with "Add WhatsApp" to `settings/details`, hidden without `account:details:change` (as Wines does, and the access pattern's "hidden, never disabled"). Its keys (`copy`, `copied`, `open`, `addWhatsapp`, `noWhatsappLinkEarly`) are in `cellar`'s locales, since `account` never knows a product's text.
- With Cellar off, no Cellar line; the address can still be set (the form doesn't change).
- Tests: the page (no lines without an address; a line once there's one, and once it's claimed; as a value without `account:address:claim`; none with Cellar off, or without `cellar:wines:list`; axe); `CellarLinkLine` (its link with Copy and Open, the warning with and without Add WhatsApp, none with WhatsApp, Portuguese); `LinkRow` and `useCopied`.
- Docs: `shared-link.md` (the line, the keys, Add WhatsApp without `account:details:change`, the warning's owner), `features.md` (`LinkRow`, `useCopied`, `linkLine` with `hasModule`).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `#shared-link-read-only` still draws Copy and Open on the Cellar line; the page doc, `features.md` and AC #2 say the link shows as a value, so it does.
- "A line per product that's on" is read as `features.md` says it, "each module you have": `hasModule`, Cellar on and `cellar:wines:list` held, as the home's cards.
- Features hold no HTML, so the row is `ui/`'s `LinkRow`; Copy and Open are its own, given their labels, and the notice's action is the app's `Link` through `asChild`, as `ModuleCard` takes its links.
- `CellarLinkLine` takes the `accountId` for Add WhatsApp from the Shared link route's params (`useParams({ from })`), since `linkLine`'s props are the three `features.md` gives.
- Review: five points, all agreed and fixed: the "No WhatsApp" state's owner is `CellarLinkLine`, not the page; Copy and Open tested once, in `LinkRow`, not again in the part and the page; the 2 seconds tested once, in `useCopied`, not again in `CopyableId`; `useParams({ from })` instead of a fallback `accountId`; `features.md`'s line on which modules draw a line.
- Left out, pre-existing: `test/ui/initials.test.ts` never runs (the browser project takes only `.tsx` under `test/ui/`, and jsdom excludes `test/ui/`).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/69
<!-- SECTION:FINAL_SUMMARY:END -->
