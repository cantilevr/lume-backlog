---
id: LUME-243
title: 'Shared link: each product''s link'
status: To Do
assignee: []
created_date: '2026-12-15T00:45:02Z'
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
