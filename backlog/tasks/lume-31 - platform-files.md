---
id: LUME-31
title: 'platform: files'
status: In Review
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-02T00:05:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-30
  - LUME-15
type: feature
project: lume-api
ordinal: 31000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-api docs/patterns/files.md, modules/platform/files/files.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 signUpload returns a presigned URL at R2's S3 address for a pending key, valid 10 minutes
- [ ] #2 describe reads a file's size and first bytes; FileRules refuses a wrong type or size; copy moves it to its final key
- [ ] #3 delete removes a key and list returns a prefix's files with size and modified time
- [ ] #4 publicUrl is `lume.files.public-base-url` plus the key
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
I agreed these choices with the user before writing code: AWS SDK v2, build `signDownload`, no size limit enforced at upload, the refusal codes carried in `FileRules`, and S3Mock in place of MinIO.

- **Package:** `platform.files`, flat like the other `platform` packages. It holds `FileKey`, `FileStore`, `StoredFile`, `StoredFileInfo`, `FileType`, `FileRules`, `Upload`, `FileKeys`, `R2FileStore`, `FilesSettings` and `FilesConfig`.
- **Client:** AWS SDK v2 (`software.amazon.awssdk:s3`, with its BOM, without the Netty client). `FilesConfig` makes the `S3Client` and the `S3Presigner` from `lume.files.*`: region `auto`, path-style addressing, and checksums only when required.
- **`FileStore` (R2FileStore):**
  - `signUpload`: a presigned `PUT` that signs `Content-Type`.
  - `describe`: a `HEAD`, then a ranged `GET` of the first 16 bytes. The `GET` is skipped for an empty file, and nothing at the key returns `null`.
  - `copy`: R2's own copy.
  - `delete`: removes one key.
  - `list`: reads every page of the prefix.
  - `publicUrl`: the base address + the key.
  - `signDownload`: a presigned `GET`.
- **`FileType`:** recognised by hex signatures, where `??` matches any byte. Each type has its media type and extension.
- **`FileRules(types, maxSize, wrongType, tooLarge)`:** `check` throws `InvalidValue` with `allowed` or `max`. The module wraps it in a field error for its own field.
- **`FileKeys`:** `pending` and `final` keys use a random UUIDv4. `pendingPrefix` and `prefix` give the two prefixes.
- **`OutsideCalls`:** the docs say it comes with the first adapter, so it comes with this one. `record(OutsideCall)` writes the outside-call line and the `lume.outside.call` timer.
- **Tests:**
  - Domain tests for `FileType`, `FileRules` and `FileKeys`.
  - `R2FileStoreTest`, against S3Mock in a container.
- **Fixtures:** `FakeFileStore`, imported by `UseCaseTest` and `WebTest`. The test task sets placeholder `lume.files.*` values.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **MinIO is gone:** its images can't be pulled any more (Docker Hub says the repository doesn't exist; quay.io answers 401). With the user's agreement, the adapter tests use S3Mock (`adobe/s3mock:5.2.3`) as a plain `GenericContainer`, with no extra dependency. The test makes the bucket itself.
- **`OutsideCalls` takes one `OutsideCall` value:** six parameters is over detekt's limit.
  - Its `outcome` is `done` or `failed`; the docs named the tag but not its values. A `HEAD` answered 404 counts as `done`, because "nothing there" is an answer.
  - A `done` line is INFO and a `failed` one WARN. The failure is thrown on, and whoever runs the work writes the ERROR.
- **URIs, not URLs:** the API returns `java.net.URI`. `java.net.URL`'s `equals` resolves DNS.
- **`StoredFile` is a plain class**, since a data class with a `ByteArray` compares by reference.
- **Ranged `GET` and empty files:** a range on an empty object is refused (416), so `describe` skips the `GET` when the size is 0.
- **Not tested:** `list` across more than one page (1,000+ objects). The paging loop is plain `ListObjectsV2` continuation.
- **Upload size:** not enforced at upload; `patterns/files.md` now says so. Signing `Content-Length` was the alternative; R2's behaviour couldn't be checked here.
<!-- SECTION:NOTES:END -->
