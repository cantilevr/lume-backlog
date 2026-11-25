---
id: doc-5
title: System overview
type: other
created_date: '2026-11-20T01:28:00Z'
updated_date: '2026-11-25T22:15:00Z'
---
What lume runs on. This doc is a snapshot of the system as it is: when something changes, the doc
changes. A deployable's own internals are documented in its repo.

## Deployables

| Deployable | Repo | What it does | Built with | Runs on |
|---|---|---|---|---|
| API | `lume-api` | Every product's business rules and data | Kotlin, Spring Boot | Kubernetes |
| Back office | `lume-backoffice` | The app customers manage their products from | React, Vite, TanStack Router, TanStack Query | Cloudflare Pages |
| Cellar | `lume-cellar` | Cellar's public catalogue, the link a seller shares | React, Next.js | Kubernetes |

Public apps are named for their audience: `lume-cellar` for wine buyers, `lume-guest` for restaurant
guests, shared by every product that faces them.

Restaurant apps are built with React Native, for iPhone and Android.

`lume-cli`, in its own repo, is the internal command-line tool that invites customers and turns products
on. It is built with TypeScript and oclif, runs on your machine, and calls the API's admin endpoints.

```mermaid
flowchart LR
  staff([Customers]) --> backoffice[lume-backoffice<br/>Cloudflare Pages]
  buyers([Wine buyers]) --> cellar[lume-cellar<br/>Next.js]
  backoffice -->|lume-api-client| api[lume-api<br/>Spring Boot]
  cellar -->|lume-api-client| api
  cli([lume-cli]) -->|lume-api-admin-client| api
  api --> db[(Postgres)]
  api --> files[(Spaces<br/>photos, PDFs)]
  api --> email[Resend<br/>email]
  api --> sms[Twilio<br/>SMS, WhatsApp]
  api --> stripe[Stripe<br/>payments]
```

## Addresses

| What | Address |
|---|---|
| Back office | `app.<domain>` |
| API | `api.<domain>` |
| Cellar catalogues | `cellar.<domain>/<seller>` |
| Public files (logos, photos) | `files.<domain>` |

## Shared packages

| Package | Repo | What it holds |
|---|---|---|
| `@cantilevr/lume-api-client` | `lume-api` | The typed client for the apps, generated from the OpenAPI spec springdoc produces from the API's controllers |
| `@cantilevr/lume-api-admin-client` | `lume-api` | The typed client for the admin endpoints, from their own group in the spec, for `lume-cli` only |
| `@cantilevr/lume-ui` | `lume-ui` | React components built on shadcn/ui |

## Infrastructure

| Piece | Where |
|---|---|
| Cluster | DigitalOcean managed Kubernetes, Frankfurt: one 4 GB node and a load balancer |
| Database | DigitalOcean managed Postgres, one node |
| Files | DigitalOcean Spaces |
| Back office hosting | Cloudflare Pages |
| DNS | Cloudflare |
| Email | Resend, sending as `no-reply@<domain>`, with the domain's DNS records set up with Resend |
| SMS and WhatsApp | Twilio: SMS from its Ireland region (IE1), WhatsApp from the United States |
| Payments | Stripe, each restaurant with its own connected account |
| Code, CI, packages, images | GitHub, `cantilevr` organisation: Actions, Packages, Container Registry |
| Infrastructure as code | `lume-infra`: Terraform for DigitalOcean resources, a Helm chart per app |
| Deploys | Argo CD syncs the cluster from `lume-infra` |

There is one environment, production. Budget: at most EUR 62 a month including VAT. There is no
redundancy: one node, one database node.

## Open

- **The domain.** lume has none yet; cantilevr may get its own.
