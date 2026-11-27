---
id: LUME-11
title: The zone and Resend's records
status: In Progress
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-27T11:01:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-9
type: chore
project: lume-infra
ordinal: 11000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: doc-5 Infrastructure
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Cloudflare's zone settings for lumeserve.com are in Terraform, with SSL set to Full (strict)
- [ ] #2 Resend's DNS records are in Terraform, their values as variables taken from Resend, and Resend shows the domain verified
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Add the Cloudflare provider (`cloudflare/cloudflare` `~> 5.29`) to `versions.tf` and the lock file. CI passes `CLOUDFLARE_API_TOKEN`, which the provider reads from the environment.
- `terraform/cloudflare.tf`, one file for the provider's resources (docs/README.md, Layout):
  - The zone already exists (you pointed `lumeserve.com`'s nameservers at Cloudflare in LUME-1), so Terraform reads it with a `cloudflare_zone` data source, looked up by name, and doesn't create it.
  - Zone settings, one `cloudflare_zone_setting` each: `ssl` = `strict` (Full (strict)), `always_use_https` = `on`, `min_tls_version` = `1.2`.
  - Resend's records as `cloudflare_dns_record`, none proxied: the MX and the SPF TXT on `send`, the DKIM TXT on `resend._domainkey`, and a DMARC TXT on `_dmarc` with `v=DMARC1; p=none;`.
- `terraform/variables.tf` declares Resend's values (the DKIM key, the MX host, the SPF value). `terraform/resend.auto.tfvars` holds them, copied from Resend's domain page; they are public DNS values, so they are committed and show up in the plan.
- Update docs/README.md: Layout (`resend.auto.tfvars`) and the zone settings and records Terraform holds.

Agreed with the user, not settled by the docs: the HTTPS and TLS 1.2 settings, DMARC `p=none`, and the values in a committed tfvars file.
<!-- SECTION:PLAN:END -->
