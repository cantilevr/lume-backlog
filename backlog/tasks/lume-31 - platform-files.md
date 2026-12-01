---
id: LUME-31
title: 'platform: files'
status: In Progress
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-01T23:50:00Z'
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
I agreed these choices with the user before writing code: AWS SDK v2, build `signDownload`, no size limit enforced at upload, and the refusal codes carried in `FileRules`.

- **Package:** `platform.files`, flat like the other `platform` packages. It holds `FileKey`, `FileStore`, `StoredFile`, `StoredFileInfo`, `FileType`, `FileRules`, `Upload`, `FileKeys`, `R2FileStore` and `FilesConfig`.
- **Client:** AWS SDK v2 (`software.amazon.awssdk:s3`, with its BOM). `S3Client` and `S3Presigner` use `lume.files.endpoint`, region `auto`, path-style addressing, and the bucket's keys. Checksums are sent only when required, which R2 needs. The settings bind to a `@ConfigurationProperties` class (`lume.files.bucket`, `endpoint`, `access-key-id`, `secret-access-key`, `public-base-url`).
- **`FileStore` (R2FileStore):**
  - `signUpload(key, contentType, ttl)`: a presigned `PUT` that signs `Content-Type`, at R2's S3 address.
  - `describe(key)`: a `HEAD` for the size, then a ranged `GET` for the first 16 bytes. It returns `null` when nothing is stored at the key.
  - `copy(from, to)`: a server-side `CopyObject`.
  - `delete(key)`: deletes one object.
  - `list(prefix)`: pages through `ListObjectsV2` and returns key, size and modified time.
  - `publicUrl(key)`: `public-base-url` + `/` + key.
  - `signDownload(key, ttl)`: a presigned `GET`.
- **`FileType`:** PNG, JPEG, WebP and PDF, recognised by their first bytes (magic numbers). Each type has its MIME type and extension.
- **`FileRules(types, maxSize, wrongType, tooLarge)`:** `check(file)` returns the `FileType`. Otherwise it throws `InvalidValue(wrongType, allowed = the types)` or `InvalidValue(tooLarge, max = maxSize)`. The module wraps that into a field error for its own field.
- **`FileKeys`:** `pending(account)` builds `pending/accounts/<accountId>/<uuid>`. `final(account, module, type)` builds `accounts/<accountId>/<module key>/<uuid>.<ext>`. Both use a random UUIDv4, so a public key can't be guessed.
- **Size at upload:** not enforced. The command's `describe` + `FileRules` check catches a file that is too large. `patterns/files.md` will say so.
- **Tests:**
  - `R2FileStoreTest` runs against MinIO through Testcontainers (`testcontainers-minio`). It checks: an upload through the signed URL lands, and the URL has the right host and expires in 10 minutes; `describe` returns the size and first bytes, or null; `copy`; `delete`; `list` returns size and modified time; `publicUrl`; `signDownload` reads the file back.
  - Domain tests: `FileTypeTest`, `FileRulesTest`, `FileKeysTest`.
- **Test fixtures:** `FakeFileStore`, a `@Primary` `@TestComponent` in `platform.testing.fixtures`, imported by `UseCaseTest` and `WebTest`. The test task sets placeholder `lume.files.*` values, so the real `R2FileStore` can be created in every context. It makes no network call when it starts.
- **Docs:**
  - `modules/platform/files/files.md`: the classes as built, and `FileRules`' codes.
  - `patterns/files.md`: the size isn't enforced at upload.
  - `modules/platform/testing/testing.md`: `FakeFileStore`.
<!-- SECTION:PLAN:END -->
