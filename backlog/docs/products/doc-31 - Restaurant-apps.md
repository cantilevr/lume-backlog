---
id: doc-31
title: Restaurant apps
type: specification
created_date: '2026-11-21T01:26:00Z'
updated_date: '2026-11-24T02:09:00Z'
---
Each restaurant's own app, in its name and colours, where its guests do everything with it in one place:
book, order, pay, collect loyalty and hear its news. One app per account, covering all its venues.

## Who uses it

```mermaid
usecase-beta
direction LR
actor guest("Guests")
actor owner("Owner or manager")
systemBoundary restaurantapps["Restaurant apps"]
  uc1("1 Brand and publish the app")
  uc2("2 Sign in with a phone number")
  uc3("3 Book")
  uc4("4 Collect loyalty")
  uc5("5 See their visits")
  uc6("6 Get news and campaigns")
  uc7("7 Order")
  uc8("8 Pay")
  uc9("9 Order own delivery")
  uc10("10 Sign in with Apple or Google")
  uc11("11 Buy gift cards")
end
owner --> uc1
guest --> uc2
guest --> uc3
guest --> uc4
guest --> uc5
guest --> uc6
guest --> uc7
guest --> uc8
guest --> uc9
guest --> uc10
guest --> uc11
```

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
