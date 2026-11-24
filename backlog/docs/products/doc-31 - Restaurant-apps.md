---
id: doc-31
title: Restaurant apps
type: specification
created_date: '2026-11-21T01:26:00Z'
updated_date: '2026-11-24T00:09:00Z'
---
Each restaurant's own app, in its name and colours, where its guests do everything with it in one place:
book, order, pay, collect loyalty and hear its news. One app per account, covering all its venues.

## Who uses it

| Who | Uses Restaurant apps to |
|---|---|
| Guests | Book, order, pay, collect loyalty, see their visits, buy gift cards, get the restaurant's news |
| Owner or manager | Brand the app and have it published |

## Where it's used

| Where | What happens there |
|---|---|
| The restaurant's own app, on iPhone and Android | Everything guests do |
| Restaurant apps' module in Backoffice | The app's name, logo, colours and icon; publishing it |

## Capabilities

In order of priority. How the order is set is in the README, under "How work is planned".

| # | Capability | Value | Effort | Needs |
|---|---|---|---|---|
| 1 | Native apps for iPhone and Android, with the restaurant's branding (name, logo, colours, app icon) set in Backoffice. Published in the App Store and Google Play from the restaurant's own developer accounts, which Apple requires for apps made from a template; lume does the publishing | High | High | Backoffice 1 |
| 2 | Guest accounts, signed in with a phone number (a code by SMS). The phone number links the account to the guest's record in CRM, history included | High | Medium | 1, CRM 1 |
| 3 | Booking (Reservations) | High | Medium | 2, Reservations 6 |
| 4 | Loyalty, with the restaurant's rules (CRM) | High | Medium | 2, CRM 12 |
| 5 | The guest's visits | Medium | Low | 2 |
| 6 | The restaurant's news and campaigns, as notifications | Medium | Medium | 1, CRM 4 |
| 7 | Ordering to the table or for takeaway (Orders) | Medium | Medium | 2, Orders 8, Orders 10 |
| 8 | Paying (Payments) | Medium | Medium | 7, Payments 8 |
| 9 | Ordering the restaurant's own delivery (Delivery) | Medium | Medium | 7, Delivery 6 |
| 10 | Signing in with Apple or Google; an email linked afterwards | Low | Medium | 2 |
| 11 | Gift cards bought in the app | Low | Medium | 8, Payments 10 |
