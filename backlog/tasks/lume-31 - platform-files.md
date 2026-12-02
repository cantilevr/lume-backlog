---
id: LUME-31
title: 'platform: files'
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-02T00:38:00Z'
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
- [x] #1 signUpload returns a presigned URL at R2's S3 address for a pending key, valid 10 minutes
- [x] #2 describe reads a file's size and first bytes; FileRules refuses a wrong type or size; copy moves it to its final key
- [x] #3 delete removes a key and list returns a prefix's files with size and modified time
- [x] #4 publicUrl is `lume.files.public-base-url` plus the key
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
I agreed these choices with the user before writing code: AWS SDK v2, build `signDownload`, no size limit enforced at upload, the refusal codes carried in `FileRules`, and S3Mock in place of MinIO.

- **Package:** `platform.files`, flat like the other `platform` packages. It holds `FileKey`, `FileStore`, `StoredFile`, `StoredFileInfo`, `FileType`, `FileRules`, `Upload`, `FileKeys`, `R2FileStore`, `FilesSettings` and `FilesConfig`.
- **Client:** AWS SDK v2 (`software.amazon.awssdk:s3`, with its BOM, without the Netty client). `FilesConfig` makes the `S3Client` and the `S3Presigner` from `lume.files.*`: region `auto`, path-style addressing, and checksums only when required.
- **`FileStore` (R2FileStore):**
  - `signUpload`: a presigned `PUT` that signs `Content-Type`.
  - `describe`: a `HEAD` for the size and ETag, then a ranged `GET` of the first 16 bytes of that version (`If-Match`). The `GET` is skipped for an empty file. Nothing at the key, or a file changed between the two calls, returns `null`.
  - `copy(file, to, type)`: R2's own copy of the version that was checked only (`copy-source-if-match`). It answers `false` if the file was replaced or deleted since. The copy gets the detected type's media type (`REPLACE`).
  - `delete`: removes one key.
  - `list`: reads every page of the prefix.
  - `publicUrl`: the base address + the key.
  - `signDownload`: a presigned `GET`.
- **`FileType`:** recognised by hex signatures, where `??` matches any byte. Each type has its media type and extension. `ofMediaType` looks up a declared type.
- **`FileRules(types, maxSize, wrongType, tooLarge)`:** `checkDeclared(contentType, size)` checks what the app declares before uploading, and `check(file)` checks the stored file. Both throw `InvalidValue` with `allowed` or `max`. The module wraps it in a field error for its own field.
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

- **After a fresh-context review** (all fixes agreed with the user):
  - **A file could be swapped between the check and the copy:** the presigned URL can be used again for 10 minutes. The fix keeps the ETag from the `HEAD` on `StoredFile`. The `GET` sends `If-Match`, and the copy sends `x-amz-copy-source-if-match`. A 412 or 404 counts as an answer (`done`): `describe` returns `null` and `copy` returns `false`, and the module refuses either as not uploaded. `change-logo.md` gets that refusal row.
  - **Declared checks:** `FileRules.checkDeclared` and `FileType.ofMediaType`, so LUME-73 doesn't repeat the codes.
  - **Real type on copy:** the copy stores the detected type, so a JPEG declared as PNG is served as `image/jpeg`.
  - **`FakeFileStore`:** each `put` and `copy` gets a fresh ETag and the clock's time, and `copy` refuses a version that's gone. `typeOf` reads the type a copy stored.
  - **S3Mock's limits:** S3Mock doesn't check signatures and ignores the copy's new type. So the tests check the URL's `X-Amz-SignedHeaders` and the copy request's headers, captured by an SDK interceptor. The download test no longer claims to test expiry.
  - **More tests:** `OutsideCallsTest` (the line's fields, INFO for done and WARN for failed, the timer), deleting a missing key, and given/when/then markers throughout.
  - **Code:** `OutsideCalls` picks the level with a `when` over the outcome. `R2FileStore.call` no longer takes a `Pair`: the status comes from the SDK response or exception.
  - **Docs:** `files.md` says the size isn't signed or enforced at upload, and `configuration.md` gives R2's EU address (`.eu.r2.cloudflarestorage.com`).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/16
<!-- SECTION:FINAL_SUMMARY:END -->
