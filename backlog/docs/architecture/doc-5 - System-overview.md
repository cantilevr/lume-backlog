---
id: doc-5
title: System overview
type: other
created_date: '2026-11-20T01:28:00Z'
updated_date: '2026-12-25T19:37:00Z'
---
What lume runs on. This doc is a snapshot of the system as it is: when something changes, the doc
changes. A deployable's own internals are documented in its repo.

## Deployables

| Deployable | Repo | What it does | Built with | Runs on |
|---|---|---|---|---|
| API | `lume-api` | Every product's business rules and data | Kotlin, Spring Boot | Kubernetes |
| Console | `lume-console` | The app customers manage their products from | React, Vite, TanStack Router, TanStack Query | Cloudflare Pages |
| Cellar | `lume-cellar` | Cellar's public catalogue, the link a seller shares | React, Next.js | Kubernetes |
| Site | `lume-site` | lume's public site and legal texts | Astro | Cloudflare Pages |

Public apps are named for their audience: `lume-cellar` for wine buyers, `lume-guest` for restaurant
guests, shared by every product that faces them.

Restaurant apps are built with React Native, for iPhone and Android.

`lume-cli`, in its own repo, is the internal command-line tool that invites customers and turns products
on. It is built with TypeScript and oclif, runs on your machine, and calls the API's admin endpoints.

```mermaid
flowchart LR
  staff([Customers]) --> console[lume-console<br/>Cloudflare Pages]
  buyers([Wine buyers]) --> cellar[lume-cellar<br/>Next.js]
  visitors([Visitors]) --> site[lume-site<br/>Cloudflare Pages]
  console -->|lume-api-client| api[lume-api<br/>Spring Boot]
  cellar -->|lume-api-client| api
  cli([lume-cli]) -->|lume-api-admin-client| api
  api --> db[(Postgres)]
  api --> files[(R2<br/>photos, PDFs)]
  api --> ai[OpenRouter<br/>import's AI model]
  api --> email[Resend<br/>email]
  api --> sms[Twilio<br/>SMS, WhatsApp]
  api --> stripe[Stripe<br/>payments]
```

## Addresses

| What | Address |
|---|---|
| Site | `lumeserve.com`, with `www.lumeserve.com` redirecting to it |
| Console | `console.lumeserve.com` |
| API | `api.lumeserve.com` |
| Cellar catalogues | `cellar.lumeserve.com/<seller>` |
| Public files (logos, photos) | `files.lumeserve.com` |
| Argo CD's UI, only for you | `argocd.lumeserve.com` |

## Shared packages

| Package | Repo | What it holds |
|---|---|---|
| `@cantilevr/lume-api-client` | `lume-api` | The typed client for the apps, generated from the OpenAPI spec springdoc produces from the API's controllers |
| `@cantilevr/lume-api-admin-client` | `lume-api` | The typed client for the admin endpoints, from their own group in the spec, `openapi-admin.json`, for `lume-cli` only |
| `@cantilevr/lume-tokens` | `lume-tokens` | The design tokens, built with Style Dictionary: CSS variables for the web apps, TypeScript values for the emails. Each app owns its components |

## Infrastructure

| Piece | Where |
|---|---|
| Cluster | Hetzner Cloud, Nuremberg: one `cax21` server (4 Arm vCPUs, 8 GB) running k3s, with no load balancer |
| Database | Postgres 18 in the cluster, one instance run by CloudNativePG. Backed up to R2 (`lume-db-backups`, EU): WAL continuously and a base backup nightly, kept 7 days |
| Files | Cloudflare R2: a public bucket, `lume-files`, served at `files.lumeserve.com`, and a private one for the files sellers import, never served |
| Console and site hosting | Cloudflare Pages |
| DNS | Cloudflare, for `lumeserve.com`: SSL Full (strict), Always Use HTTPS, TLS 1.2 at least, and a DMARC record with `p=none` |
| Edge | Cloudflare proxies `lumeserve.com`, `www`, `console`, `api`, `cellar`, `files` and `argocd` and terminates TLS; `www` redirects to `lumeserve.com`. Cloudflare Access stands in front of `argocd`, letting in only your email with an emailed code. Cloudflare keeps lume-cellar's resized photos, `/_next/image` on `cellar.lumeserve.com`, for 30 days, through the cache rule in `lume-infra` |
| Ingress | A Cloudflare Tunnel: `cloudflared` in the cluster connects out to Cloudflare, which sends `api.lumeserve.com` to the API, `cellar.lumeserve.com` to lume-cellar and `argocd.lumeserve.com` to Argo CD's UI; nothing in the cluster is reachable from outside except the Kubernetes API |
| API network policy | k3s enforces network policies. Because the API trusts `CF-Connecting-IP`, only the tunnel (the `cloudflared` namespace) and lume-cellar's pods reach its port 8080, and only the `monitoring` namespace reaches its port 8081. Traffic from the server itself, such as the kubelet's probes, is always allowed |
| AI model | OpenRouter, for Cellar's import: a free model while Cellar is tested |
| Email | Resend, sending as `no-reply@lumeserve.com`, with the domain's DNS records set up with Resend. lume also receives mail, through Cloudflare Email Routing: `privacidade@lumeserve.com` is forwarded to your Gmail inbox (`ALERT_EMAIL`) |
| SMS and WhatsApp | Twilio: SMS from its Ireland region (IE1), WhatsApp from the United States |
| Payments | Stripe, each restaurant with its own connected account |
| Code, CI, packages, images | GitHub, `cantilevr` organisation: Actions, Packages, Container Registry |
| Infrastructure as code | `lume-infra`: Terraform for Hetzner Cloud (the server and its firewall), Cloudflare (DNS, Pages, R2, the tunnel, Access), Grafana Cloud and Sentry, with its state in R2; a Helm chart per app |
| Secrets | SOPS with age in `lume-infra`, decrypted by Argo CD with ksops; what Terraform generates, it writes into the cluster itself |
| Deploys | Argo CD syncs the cluster from `lume-infra`; its UI is at `argocd.lumeserve.com` |
| Logs, metrics, traces, alerts | Grafana Cloud, free tier, EU region: logs, metrics and traces kept 14 days |
| Errors | Sentry, free tier, EU region: the API, Console, lume-cellar and the restaurant apps report their errors |
| Collector | Grafana Alloy in the cluster, from Grafana's Kubernetes monitoring Helm chart in `lume-infra`, with a memory limit |
| Monitoring configuration | `lume-infra`: Grafana's alert rules, uptime checks and contact points, and the Sentry projects and their keys, as Terraform |

There is one environment, production. There is no redundancy: one server, one database instance.

## Rate limits

`lume-api` limits requests per minute, counting in memory. A person's requests count against the
person, across every account, at 600 a minute; an anonymous caller's against the address in
`CF-Connecting-IP` (an IPv6 address by its /64), at 120 a minute. A request without that header, and
the OAuth token and revocation calls, which come from shared addresses, are not counted by address.
A request over its limit is refused with a 429 and `Retry-After`; on `/oauth/...` the body is OAuth's
`temporarily_unavailable`. Each refusal is counted in the `lume.limit.refused` metric, and a job
every minute forgets callers not seen for two minutes. Both numbers are set in the API's
configuration. The management port is not limited.

## Observability

Apps write their logs to standard output as JSON and expose their metrics at an address; they don't
know where either goes. The API also sends its traces to Alloy. Alloy collects the logs and metrics
of every pod, the node's figures, and the database's from CloudNativePG's exporter, and sends
them to Grafana Cloud with the traces. Each app sends its errors straight to Sentry.

Grafana's synthetic monitoring runs two uptime checks, lume-api's and lume-cellar's, each every 4
minutes from Frankfurt and London. The API's health address checks the database too.

```mermaid
flowchart LR
  subgraph cluster[Kubernetes]
    api[lume-api]
    cellar[lume-cellar]
    alloy[Grafana Alloy]
  end
  api -->|logs, metrics, traces| alloy
  cellar -->|logs| alloy
  db[(Postgres)] -->|metrics| alloy
  alloy --> grafana[Grafana Cloud<br/>logs, metrics, alerts]
  grafana -->|health check every 4 minutes| api
  grafana -->|health check every 4 minutes| cellar
  api -->|errors| sentry[Sentry]
  cellar -->|errors| sentry
  console[lume-console] -->|errors| sentry
  grafana -->|urgent| phone([Phone, Grafana IRM app])
  grafana -->|the rest| mail([Email])
  sentry -->|new errors| mail
```

Urgent alerts arrive as a push notification from Grafana IRM's mobile app. The rest arrive by email.

| Alert | Fires when | Level |
|---|---|---|
| API unreachable | The uptime check's latest run fails from both places | Urgent |
| lume-cellar unreachable | lume-cellar's uptime check's latest run fails from both places | Urgent |
| API keeps restarting | The API's pod restarts 3 times in 15 minutes | Urgent |
| lume-cellar keeps restarting | lume-cellar's pod restarts 3 times in 15 minutes | Email |
| Node out of memory | Above 90% for 10 minutes | Urgent |
| Node out of disk | Above 90% | Urgent |
| A new error | A Sentry project's error monitor sees a new issue | Email |
| Errors rising | More than 1% of the API's requests answer 5xx for 15 minutes | Email |
| An event can't be delivered | Its delivery has failed 10 times | Email |
| A job failed | A scheduled job ends in an error | Email |
| A job stopped running | A job hasn't succeeded in twice its interval | Email |
| Database getting full | The server's disk, which holds the database, above 80% | Email |
| Database busy | Postgres uses more than 80% of the server's CPUs for 30 minutes | Email |
| A free tier running out | Grafana's metrics, logs or traces pass 80% of the free tier; synthetic monitoring is left out, its use being fixed at about 86% (86,400 of 100,000 runs a month, for two checks every 4 minutes, by the quota's own count; Grafana's checks page shows half that). Sentry sends its own quota emails | Email |
| Telemetry stopped | No node metrics for 10 minutes, so Alloy may have stopped | Email |
