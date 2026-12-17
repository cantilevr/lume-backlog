---
id: doc-3
title: Roadmap
type: other
created_date: '2026-11-20T00:41:00Z'
updated_date: '2026-12-17T22:43:30Z'
---
The order lume is built in. The work is grouped into stages: after each one, lume can sell something it
could not before. Cellar is the exception: sellers use their catalogue with lume, free while it is tested. A stage holds one or more releases, each with its own release document next to this
one, listing its deliverables in order. The order can change later; this is the current plan.

## Stages

A stage brings the High and Medium capabilities of its products. Low ones wait until customers ask for
them, in the order they ask; Menu 4, 5 and 6 are the exception, in stage 2.

| # | Stage | Releases | Brings |
|---|---|---|---|
| 0 | **Foundation** | Foundation | Infrastructure. Console 1, 2. `lume-cli` 1, 2, 4 |
| 1 | **Cellar** | Cellar | Cellar 1 to 4, 6. Console 6, 16. Agents 1, 2 |
| 2 | **Menu** | Menu | Menu 1 to 6. Console 3, 4, 5, 8, 9, 11, 17. `lume-cli` 3 |
| 3 | **Run the room** | Team, Floor, Reservations, CRM | Team 1 to 6. Floor 1 to 6. Reservations 1 to 7, 11, 12. CRM 1 to 6, 8, 9. Console 7, 10, 12, 13 |
| 4 | **POS** | POS | Invoicing 1 to 3 first, then Orders 1 to 8, 10, 11, Kitchen 1 to 6, Payments 1 to 9, Invoicing 4 to 9. Team 8, Floor 9, CRM 7. Menu 7 |
| 5 | **Growth** | Delivery, Stock, Analytics, Restaurant apps | Their High and Medium capabilities. CRM 12, loyalty, in the Restaurant apps release. Reservations 9, no-shows, in the Analytics release |

A capability waiting on an outside approval that has not come when its turn does moves to the end of
its stage, and the stage ships without it if it is still waiting.

## Later

Low-value deliverables that span several products, in the order customers ask for them.

| Deliverable | Brings |
|---|---|
| Search | **Console:** 14 search across products |
| History and undo | **Console:** 15 a history of changes, with undo. **Team:** 7, **Floor:** 7, **Reservations:** 10, **Orders:** 9, **Kitchen:** 7, **Delivery:** 9, **Stock:** 10 undo in the apps |

## Releases

Within a stage, releases ship in this order.

| # | Release | Stage | Notes |
|---|---|---|---|
| 0 | **Foundation** | 0 | |
| 1 | **Cellar** | 1 | |
| 2 | **Menu** | 2 | Out by **1 March 2027** |
| 3 | **Team** | 3 | Staff need accounts before they use Floor |
| 4 | **Floor** | 3 | |
| 5 | **Reservations** | 3 | |
| 6 | **CRM** | 3 | Reservations give it its first guests |
| 7 | **POS** | 4 | Orders, Kitchen, Payments and Invoicing replace a POS only together, so they ship as one release, the largest on the roadmap. Invoicing is lume's own, certified by the AT, and is built first so the AT's review runs while the rest is built |
| 8 | **Delivery** | 5 | |
| 9 | **Stock** | 5 | |
| 10 | **Analytics** | 5 | Each product may add its own reports along the way |
| 11 | **Restaurant apps** | 5 | Each restaurant's own app, needing Menu, Orders, Payments, Reservations and CRM first |

## Lead times

What outside parties take their own time over, and when to start it. How each is started, and where
each stands, is in Approvals (doc-44).

| Start | What | Needed by |
|---|---|---|
| Now | Apply to TheFork, Meta (WhatsApp Business) and Google (Reserve with Google) | Reservations 4, 7, 12 |
| Now | Apply for Google's Business Profile API | CRM 8 |
| Now | What doc-20 Legal and compliance requires before selling | The first sale, in stage 2 |
| During stage 2 | lume's Apple and Google developer accounts, as a company, with a D-U-N-S number | The first staff app, in stage 3 |
| During stage 3 | Stripe Terminal, a card reader, Apple's Tap to Pay permission | Payments 2 |
| After POS: SAF-T | Invoicing submitted to the AT, a review of at least 30 days | The POS release |
| During stage 4 | Apply to Uber Eats, Glovo and Bolt Food | Delivery 1, 4, 10 |
| During stage 4, then with each new customer | Each restaurant's own Apple and Google developer accounts, with a D-U-N-S number | Restaurant apps 1 |
