---
id: LUME-93
title: The database's backups
status: Done
assignee: []
created_date: '2026-12-05T02:07:04Z'
updated_date: '2026-12-07T00:24:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-91
type: chore
project: lume-infra
ordinal: 76600
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching. doc-20 requires 7 days of backups. Keeping them in R2 also puts them outside Hetzner, so losing the server or the Hetzner account does not lose them; the database lives on the server's own disk (LUME-91).

Decided with the user on 2026-12-06: Oracle Cloud is dropped, because its Pay As You Go upgrade declined every card and a Free Tier tenancy allows no OKE cluster, NAT or service gateway (LUME-89's apply failed on those limits). While lume is in development it runs on one Hetzner Cloud CAX21 server (4 Arm vCPUs, 8 GB, 80 GB disk, about 11 euros a month) with k3s, instead of DigitalOcean (about $50 a month). Terraform uses the hcloud provider with the lume-infra secret HCLOUD_TOKEN, a read/write token of the Hetzner project `lume`, which the user makes by hand.

Agreed design: CloudNativePG's Barman Cloud plugin; continuous WAL and a nightly base backup to a new R2 bucket, `lume-db-backups`, in R2's EU jurisdiction, with its own token allowed only that bucket; 7 days' retention.

Built from: doc-20 Legal and compliance; lume-infra docs/README.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 WAL and a nightly base backup reach lume-db-backups, and nothing older than 7 days is kept
- [x] #2 A temporary cluster restored from the backups holds the same rows as lume-db, and is deleted afterwards
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
`lume-db` is backed up to R2 with CloudNativePG's Barman Cloud plugin: continuous WAL and a nightly base backup, kept 7 days. Agreed in chat on 2026-12-07, on top of the task's design.

- **cert-manager**, which the plugin needs for the TLS between itself and the operator (agreed: rather than our own certificates, or the in-tree `barmanObjectStore`, deprecated since 1.26 and removed in 1.32): an application, `cert-manager`, from the upstream chart v1.21.3 (arm64 images), in `cert-manager`, with its CRDs.
- **The plugin:** an application, `plugin-barman-cloud`, from CloudNativePG's chart 0.9.0 (plugin v0.16.0, which needs operator 1.30 or later), in `cnpg-system`, next to the operator, its certificates issued by the chart's own self-signed issuer.
- **Terraform:** an R2 bucket, `lume-db-backups`, in the EU jurisdiction; an account token, `lume-db-backups`, allowed only that bucket's objects (like `lume-files`); a Secret, `lume-db-backups`, in `lume`, with its access key id, its secret (the token's value's SHA-256) and the region `auto`.
- **`charts/lume-db`:** an `ObjectStore`, `lume-db-backups`: `s3://lume-db-backups/` at R2's EU address, `retentionPolicy: "7d"`; WAL compressed with gzip; base backups not compressed (Barman's open bug with R2: compressed base backups fail on multipart uploads, EnterpriseDB/barman#954); the sidecar's `AWS_REQUEST_CHECKSUM_CALCULATION` and `AWS_RESPONSE_CHECKSUM_VALIDATION` at `when_required`, as the plugin's docs say for S3-compatible stores. The Cluster archives WAL through the plugin (`isWALArchiver`). A `ScheduledBackup`, `lume-db-nightly`, at 03:00 UTC, through the plugin, with a first backup right away (`immediate`).
- **The restore check (#2), by hand:** a manifest in this PR's description for a temporary Cluster, `lume-db-restore-check`, recovered from the backups; you apply it, I compare rows with `lume-db`, you delete it. It never goes on `main`.
- **Docs:** README's platform pieces, namespaces and Secrets tables, The database (backups and restoring), and Files (the second bucket).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Merging restarts `lume-db`'s one instance once, since the plugin adds a sidecar to its pod: the API loses its database for some tens of seconds.
- Argo CD has no ordering between `cert-manager`, `plugin-barman-cloud` and `lume-db`; `SkipDryRunOnMissingResource` and 5 retries (about 12 minutes) cover cert-manager's CRDs and webhook coming up. Should one give up, a manual sync of it fixes it.
- Not settled from here: whether R2 lets the bucket-scoped token (object read and write) answer Barman's HeadBucket, which every WAL upload starts with. If not, `ContinuousArchiving` turns False with a 403 in the sidecar's log, and the token needs a bucket-level permission: that would be a change to agree.
- cert-manager's three pods and the Barman sidecar have no resource requests (upstream defaults); together they're about 0.3 to 0.5 GB on the 8 GB node.
- The README describes restoring into a new Cluster only: recovering `lume-db` in place would need the chart's bootstrap changed, and a new `serverName` so two histories don't mix in the bucket.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/25
<!-- SECTION:FINAL_SUMMARY:END -->
