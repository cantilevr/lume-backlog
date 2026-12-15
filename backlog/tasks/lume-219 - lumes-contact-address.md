---
id: LUME-219
title: lume's contact address
status: Done
assignee: []
created_date: '2026-12-15T00:43:52Z'
updated_date: '2026-12-15T15:24:00Z'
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
- [x] #1 Mail to `privacidade@lumeserve.com` reaches your inbox once you verify the destination: Cloudflare Email Routing, in Terraform, with its destination read from the `ALERT_EMAIL` secret
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- In `terraform/cloudflare.tf`, Cloudflare Email Routing for `lumeserve.com`:
  - `cloudflare_email_routing_dns`: turns Email Routing on for the zone. Cloudflare adds and locks its own MX records and SPF TXT at the apex, next to the site's flattened CNAME. Resend's records (`send`, `rsend`, `resend._domainkey`) and DMARC are unchanged.
  - `cloudflare_email_routing_address`: the destination, `var.alert_email` (the `ALERT_EMAIL` secret, already given to Terraform as `TF_VAR_alert_email`). Cloudflare emails it a verification link; nothing is forwarded until you click it.
  - `cloudflare_email_routing_rule` `lume-privacidade`: mail to `privacidade@lumeserve.com` is forwarded to that destination. No catch-all, so other addresses bounce.
- `docs/README.md`: the zone section describes Email Routing; Credentials adds the token's new permissions (Email Routing Addresses, account; Email Routing Rules, zone); One-time steps add adding them and clicking the verification link.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `cloudflare_email_routing_dns` alone turns Email Routing on and makes its records; `cloudflare_email_routing_settings` would only repeat the enabling, so it isn't used. Cloudflare's MX and SPF records are locked by Email Routing and live outside Terraform, which the README now says.
- The rule forwards to `cloudflare_email_routing_address.inbox.email`, so the address exists before the rule; it stays sensitive in the plan, as the plan shows.
- The rule waits for `cloudflare_email_routing_dns`, so it isn't created on a zone without Email Routing.
- `CLOUDFLARE_API_TOKEN` needs Email Routing Rules (zone) and Email Routing Addresses (account), edit, **before this reaches `main`**: the PR's plan only reads, so it can't show a missing permission. README One-time steps, step 7.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/41
<!-- SECTION:FINAL_SUMMARY:END -->
