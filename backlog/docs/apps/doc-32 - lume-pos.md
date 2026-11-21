---
id: doc-32
title: lume-pos
type: specification
created_date: '2026-11-21T01:42:00Z'
updated_date: '2026-11-21T01:42:00Z'
---
The shared tablet or screen at the counter, where staff take orders and payments. Several people use one
device.

## Signing in

A manager signs the device in for the restaurant. Each staff member identifies with a personal PIN;
signing in clocks them in, and signing out clocks them out.

## What staff can do

| Staff can | Product |
|---|---|
| Take orders; manage each table's tab: move it, merge it, split it by person or by item | Orders |
| Follow delivery orders; pause delivery on every platform at once | Delivery |
| Take payment by card, MB WAY or cash; refund; issue and redeem gift cards | Payments |
| Take the guest's NIF; issue credit notes on refunds | Invoicing |
| Get an alert when an order is ready | Kitchen |
| Clock in and out, by signing in and out | Team |

Everything is gated by a permission the staff member's role grants.

## Working offline

When the internet drops, `lume-pos` keeps working on its own and catches up when the connection
returns:

- Orders are taken as usual. Kitchen screens cannot receive them, so `lume-pos` prints them on a
  printer on the restaurant's local network.
- Cash is taken as usual, and card payments are queued by the card reader.
- Invoices: staff fill in a paper invoice from the restaurant's pre-printed book for the guest and
  record its number on the sale. When the connection returns, lume records each one as a recovered
  paper invoice, with nothing typed in again. A restaurant can skip the paper invoice and its number;
  lume then issues the invoice when the connection returns.

A 4G backup router is recommended alongside.

## Devices

A tablet or a big screen, shared. Cards are taken with a card reader, or with Tap to Pay on the tablet
itself. A printer on the local network takes kitchen orders during an outage.

## Language

Portuguese and English.

## Look

lume's branding.
