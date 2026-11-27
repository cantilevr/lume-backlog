---
id: LUME-11
title: The zone and Resend's records
status: Done
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-27T11:11:00Z'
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
- [x] #1 Cloudflare's zone settings for lumeserve.com are in Terraform, with SSL set to Full (strict)
- [x] #2 Resend's DNS records are in Terraform, their values as variables taken from Resend, and Resend shows the domain verified
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Add the Cloudflare provider (`cloudflare/cloudflare` `~> 5.29`) to `versions.tf` and the lock file. CI passes `CLOUDFLARE_API_TOKEN` to Terraform, and the provider reads it from the environment.
- `terraform/cloudflare.tf`, one file for the provider's resources (docs/README.md, Layout):
  - The zone already exists (you pointed `lumeserve.com`'s nameservers at Cloudflare in LUME-1), so Terraform reads it with a `cloudflare_zone` data source, looked up by name, and doesn't create it.
  - Zone settings, one `cloudflare_zone_setting` each: `ssl` = `strict` (Full (strict)), `always_use_https` = `on`, `min_tls_version` = `1.2`.
  - Resend's records as `cloudflare_dns_record`, none proxied: the CNAMEs on `send` and `rsend`, the DKIM TXT on `resend._domainkey`, and a DMARC TXT on `_dmarc` with `v=DMARC1; p=none;`.
- `terraform/variables.tf` declares Resend's values (the DKIM key and the two CNAME targets). `terraform/resend.auto.tfvars` holds them, copied from Resend's domain page; they are public DNS values, so they are committed and show up in the plan.
- Update docs/README.md: Layout (`resend.auto.tfvars`) and a new "The zone" section.

Agreed with the user, not settled by the docs: the HTTPS and TLS 1.2 settings, DMARC `p=none`, and the values in a committed tfvars file.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Resend's sending records for this domain are two CNAMEs (`send` → `send.forge.rmta.net`, `rsend` → `rsend-euw1.forge.rmta.net`), not the MX and SPF TXT older Resend domains use. The SPF and bounce handling sit behind the CNAMEs, on Resend's side.
- Before this change none of the records were in DNS: `dig` against Cloudflare's own nameservers returned nothing for all four. Terraform therefore creates them, with nothing to import. Resend's page already said "Verified"; that gets re-checked after apply.
- The TXT values are sent wrapped in quotes, as Cloudflare recommends. If Cloudflare stores them differently, the first plan after apply will show a change on the TXT records; check that plan.
- The lock file holds hashes for linux_amd64 (CI), linux_arm64 and darwin_arm64.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/3
<!-- SECTION:FINAL_SUMMARY:END -->
