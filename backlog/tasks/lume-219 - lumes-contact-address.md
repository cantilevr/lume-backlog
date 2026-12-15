---
id: LUME-219
title: lume's contact address
status: In Progress
assignee: []
created_date: '2026-12-15T00:43:52Z'
updated_date: '2026-12-15T15:18:00Z'
labels:
  - site
milestone: m-3
dependencies:
  - LUME-207
type: chore
project: lume-infra
ordinal: 177000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

Built from lume-site `patterns/texts.md` (the provider's identity) and doc-20 (Open: the company): the contact is `privacidade@lumeserve.com` until the company exists.

Docs to update: doc-5, the Email row; doc-20's services table (Cloudflare Email Routing, and the mailbox it forwards to).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Mail to `privacidade@lumeserve.com` reaches your inbox once you verify the destination: Cloudflare Email Routing, in Terraform, with its destination read from the `ALERT_EMAIL` secret
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- In `terraform/cloudflare.tf`, Cloudflare Email Routing for `lumeserve.com`:
  - `cloudflare_email_routing_dns`: turns Email Routing on for the zone. Cloudflare adds and locks its own MX records and SPF TXT at the apex, next to the site's flattened CNAME. Resend's records (`send`, `rsend`, `resend._domainkey`) and DMARC are unchanged.
  - `cloudflare_email_routing_address`: the destination, `var.alert_email` (the `ALERT_EMAIL` secret, already given to Terraform as `TF_VAR_alert_email`). Cloudflare emails it a verification link; nothing is forwarded until you click it.
  - `cloudflare_email_routing_rule` `lume-privacidade`: mail to `privacidade@lumeserve.com` is forwarded to that destination. No catch-all, so other addresses bounce.
- `docs/README.md`: the zone section describes Email Routing; Credentials adds the token's new permissions (Email Routing Addresses, account; Email Routing Rules, zone); One-time steps add adding them and clicking the verification link.
<!-- SECTION:PLAN:END -->
