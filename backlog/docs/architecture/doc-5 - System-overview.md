---
id: doc-5
title: System overview
type: other
created_date: '2026-11-20T01:28:00Z'
updated_date: '2026-11-20T13:09:00Z'
---
What lume runs on, and why. This doc describes the system as it is: when a choice changes, the doc
changes, and git keeps the earlier version. A deployable's own internals are documented in its repo.

## Deployables

| Deployable | Repo | What it does | Runs on |
|---|---|---|---|
| API | `lume-api` | Every product's business rules and data | Kubernetes |
| Back office | `lume-backoffice` | The app staff work in, for every product | Cloudflare Pages |
| Cellar | `lume-cellar` | Cellar's public catalogue, the link a seller shares | Kubernetes |

An internal command-line tool, `lume-cli` in its own repo, is how you invite customers and turn products
on. It runs on your machine and calls the API's admin endpoints.

Each product with a public side gets its own public app, named after it (`lume-menu` when Menu ships,
and so on), each with its own look for its own audience.

```mermaid
flowchart LR
  staff([Staff]) --> backoffice[lume-backoffice<br/>Cloudflare Pages]
  buyers([Wine buyers]) --> cellar[lume-cellar<br/>Next.js]
  backoffice -->|lume-api-client| api[lume-api<br/>Spring Boot]
  cellar -->|lume-api-client| api
  api --> db[(Postgres)]
  api --> files[(Spaces<br/>photos, PDFs)]
  api --> email[Resend<br/>email]
  cli([lume-cli]) -->|lume-api-admin-client| api
```

## Addresses

| What | Address |
|---|---|
| Back office | `app.<domain>` |
| API | `api.<domain>` |
| Cellar catalogues | `cellar.<domain>/<seller>` |

A seller's own domain for their catalogue may come later, if sellers ask for it.

## Shared packages

| Package | Repo | What it holds |
|---|---|---|
| `@cantilevr/lume-api-client` | `lume-api` | The typed API client, generated from the API's OpenAPI spec and published by its CI |
| `@cantilevr/lume-api-admin-client` | `lume-api` | The client for the admin endpoints, from their own group in the spec, for `lume-cli` only |
| `@cantilevr/lume-ui` | `lume-ui` | React components built on shadcn/ui |

## Infrastructure

| Piece | Where |
|---|---|
| Cluster | DigitalOcean managed Kubernetes, Frankfurt: one 4 GB node and a load balancer |
| Database | DigitalOcean managed Postgres, one node |
| Files | DigitalOcean Spaces |
| Back office hosting | Cloudflare Pages |
| DNS | Cloudflare |
| Email | Resend |
| Code, CI, packages, images | GitHub, `cantilevr` organisation: Actions, Packages, Container Registry |
| Infrastructure as code | `lume-infra`: Terraform for DigitalOcean resources, a Helm chart per app |
| Deploys | Argo CD syncs the cluster from `lume-infra` |

There is one environment, production, until there are customers. Development happens locally.

Budget: at most EUR 62 a month including VAT. There is no redundancy yet (one node, one database node).
Adding it, and a staging environment, is the first spend once there are paying customers, and comes
before the POS.

## Choices

**A backend, a back office, and a public app per product.** The back office and the public pages serve
different people with different needs. A staff tool behind a login is not a fast, shareable page for
buyers, so each is built and deployed for its own job.
*Considered:* one app for everything; one public app for every product; a service per product, as in the
previous attempt, which cost more in coordination than it gave.

**Kotlin + Spring Boot for the API.** The API will hold every business rule, eventually including
orders, payments and certified invoicing. Kotlin's strict types and sealed classes model those rules
well, and Spring has mature libraries for all of it.
*Considered:* Effect, plain TypeScript (Hono), NestJS, Java + Spring, C# / .NET, Go, Rust, Django,
Elixir / Phoenix.

**`lume-cli` in TypeScript, on its own client.** The typed client already exists, so each command is a
few typed calls, and a Node tool starts instantly. The admin endpoints get their own client so the apps'
client carries none of them.
*Considered:* Kotlin, which needs a second generated client and starts slowly; admin endpoints in the
same client as the apps'.

**Postgres.** It handles everything on the roadmap, invoicing and stock included.

**React + shadcn/ui; Next.js for public apps, a Vite single-page app for the back office.** Public apps
need pages rendered on the server, for link previews and fast loads on phones. The back office sits
behind a login and needs neither, so it is static files plus API calls, with TanStack Router and
TanStack Query.
*Considered:* Next.js for both; React Router in framework mode for both; SvelteKit.

**Code-first API contract.** Spring controllers are the source of truth. springdoc generates the
OpenAPI spec from them, and the client package is generated from that spec, so the spec cannot drift
from what runs.
*Considered:* spec-first, with a hand-written OpenAPI spec in its own repo.

**Managed Kubernetes and managed Postgres on DigitalOcean, Frankfurt.** The provider runs the control
plane and the database (upgrades, backups, failover), the riskiest parts to run yourself. It is an EU
region, for GDPR, and of the providers compared, the one whose pricing is confirmed to fit the budget.
*Considered:* Kubernetes on your own VPS (k3s, Postgres in the cluster); no Kubernetes yet (Fly.io,
Render, Kamal); OVHcloud and Scaleway, European-owned but with unclear prices.

**Every app's chart in `lume-infra`, deployed by Argo CD.** Every deploy is a commit in one repo, so what
runs in the cluster is seen, audited and rolled back in one place, and the app repos stay application
code.
*Considered:* a chart in each app's repo; CI applying manifests directly; Kustomize instead of Helm.

**Catalogues under a path.** `cellar.<domain>/<seller>` needs one certificate and one route.
*Considered:* a subdomain per seller; the seller's own domain.

**Multi-repo, shared code as packages.** Each deployable has its own repo, history and pipeline. Code
used by more than one repo is published as a versioned package.
*Considered:* a monorepo; a shadcn registry for `lume-ui`.

## Open

- **The domain.** lume has none yet; cantilevr may get its own.
