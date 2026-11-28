---
id: LUME-15
title: The files bucket
status: In Progress
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-28T11:52:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-10
type: chore
project: lume-infra
ordinal: 15000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-infra docs/README.md Files; lume-api docs/patterns/files.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The R2 bucket `lume-files` is in Terraform, public at files.lumeserve.com, its custom domain
- [ ] #2 Its CORS rule allows uploads from app.lumeserve.com; a lifecycle rule deletes what is under pending/ after a day
- [ ] #3 Terraform writes its keys into `lume-api-terraform`; values.yaml gets the bucket, R2's S3 address and `lume.files.public-base-url`; R2's S3 address is a Terraform output
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
In `cloudflare.tf`, the account's id taken from the zone:

1. `cloudflare_r2_bucket` `lume-files`, in R2's EU jurisdiction.
2. `cloudflare_r2_custom_domain` `files.lumeserve.com`, enabled, minimum TLS 1.2 like the zone, which makes the bucket publicly readable there. R2's `r2.dev` address stays off.
3. `cloudflare_r2_bucket_cors`: `PUT` from `https://app.lumeserve.com`, with `Content-Type`, the one header a presigned upload sends, and preflight cached for an hour.
4. `cloudflare_r2_bucket_lifecycle`:
   - Delete what is under `pending/` after a day.
   - Keep the rule R2 adds to every new bucket, aborting multipart uploads after 7 days. Terraform owns all of a bucket's lifecycle rules, so leaving that one out would delete it.
5. The keys: a `cloudflare_account_token` `lume-files` allowed only "Workers R2 Storage Bucket Item Write", on this bucket only. R2's access key id is the token's id; its secret is the SHA-256 of the token's value.
6. An output, `r2_endpoint`, R2's S3 address: `https://<account id>.eu.r2.cloudflarestorage.com`.

Elsewhere:

- `kubernetes.tf`: `LUME_FILES_ACCESSKEYID` and `LUME_FILES_SECRETACCESSKEY` into `lume-api-terraform`.
- `environments/production/lume-api/values.yaml`: `lume.files.bucket`, `lume.files.endpoint` (the output's value) and `lume.files.public-base-url`.
- README: the Files section and the Credentials table.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Agreed with the user:**
  - Terraform makes the keys, so CI's Cloudflare token gets Account API Tokens: Edit. The user adds it.
  - The bucket is in R2's EU jurisdiction, so its S3 address has `.eu.`.
<!-- SECTION:NOTES:END -->
