---
id: LUME-12
title: Argo CD
status: Done
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-27T11:28:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-10
type: chore
project: lume-infra
ordinal: 12000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-infra docs/README.md (Layout, One-time steps)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `.sops.yaml` holds the age public key; `bootstrap/` holds Argo CD with ksops, the root application, the repository credential `lume-infra-repo` from lume-bot's App, and the command that makes the Secret `sops-age` from your copy of the age key, which is never committed; you apply it once (One-time steps 5)
- [x] #2 The root application manages itself and every application in `apps/`, following `main`
- [x] #3 A change merged there is applied without anyone running a command, and a SOPS-encrypted Secret reaches the cluster decrypted
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From lume-infra `docs/README.md` (Layout, Platform pieces, Secrets, One-time steps 3–5) and `docs/conventions.md`, with the choices agreed on the task:

- **`.sops.yaml`**: one creation rule for `secrets\.sops\.yaml$`, encrypting every value to the age public key. There is no `encrypted_regex`, so `scripts/check-sops.sh` still passes on a whole Secret manifest.
- **`apps/`**: a Helm chart following `main`, rendering:
  - `lume-root`: the Application for `apps/` itself, so it manages itself and every application the chart adds.
  - `argo-cd`: a multi-source Application. One source is the upstream `argo-cd` chart, pinned, with `$values/environments/production/argo-cd/values.yaml`. The other is `environments/production/argo-cd/`, built by kustomize with ksops.
  - Both sync automatically, with prune and self-heal.
- **`environments/production/argo-cd/`**:
  - `values.yaml`: ksops on the repo server. An init container copies `ksops` and `kustomize` in, `SOPS_AGE_KEY_FILE` points at the mounted `sops-age` Secret, and `kustomize.buildOptions` is `--enable-alpha-plugins --enable-exec`. Dex and notifications are off.
  - `kustomization.yaml` and a ksops generator over `secrets.sops.yaml`.
  - `secrets.sops.yaml`: the repository credential `lume-infra-repo` (`lume-bot`'s App id, installation id and key), encrypted.
- **`bootstrap/`**:
  - `make-repo-secret.sh`: you run it with `lume-bot`'s key file. It builds the Secret and writes it straight into `secrets.sops.yaml` through `sops`, so the key is never shown or committed in plain text.
  - `apply.sh`: you run it once (One-time steps 5). It creates `argocd`, renders the same `argo-cd` chart with the same values through `helm template` and applies it, and makes `sops-age` from your copy of the age key. It then applies `sops -d` of the repository credential and the rendered `apps/` chart.
  - After that, Argo CD manages itself, the root and the credential from `main`.
- **CI**: a `charts` workflow running `helm lint` and `helm template` on `apps/`, and `helm template` of the `argo-cd` chart with production's values.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **ksops image:** `viaductoss/ksops:v4.5.1` has no shell, so the init container runs `ksops install --with-kustomize /custom-tools`, as in ksops' own Argo CD example.
- **Release name:** the `argo-cd` Application renders with release name `argocd`, the name `bootstrap/apply.sh` uses, so Argo CD adopts what bootstrap applied (`argocd-server`, `argocd-repo-server`, …) and doesn't create a second copy.
- **Server-side apply:** Argo CD's CRDs are too big for client-side apply, so bootstrap applies with `--server-side` and the `argo-cd` Application has `ServerSideApply=true`.
- **Finalizers:** neither Application has the resources finalizer, so deleting one never cascades into deleting Argo CD.
- **Trimmed install:** Dex and notifications are off; nothing uses them yet, and the node has 4 GB. `server.insecure` is on: nothing reaches the server yet except a port-forward, and Traefik will terminate TLS (LUME-13).
- **Tested locally with a throwaway age key and a fake private key:** `make-repo-secret.sh` writes a file `scripts/check-sops.sh` accepts, and ksops' own image `kustomize build`s it back to the decrypted `lume-infra-repo` with the repository label. Both test files are deleted.
- **Helm versions:** CI pins Helm 3.22.1, per the conventions. Your machine has Helm 4.3.2, which renders these charts the same.
- **Order on `main`:** `secrets.sops.yaml` must be on `main` before `apply.sh` runs, because the `argo-cd` Application's kustomize source reads it.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/4
<!-- SECTION:FINAL_SUMMARY:END -->
