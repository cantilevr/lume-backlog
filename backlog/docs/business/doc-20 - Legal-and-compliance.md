---
id: doc-20
title: Legal and compliance
type: other
created_date: '2026-11-20T20:40:00Z'
updated_date: '2026-11-20T23:09:00Z'
---
What lume must have and do to sell legally, starting with Portugal. This doc organises the work; the
terms and policies themselves get a legal review before launch.

## Who is responsible for which data

- lume is the controller for its customers' data: the people who sign up and sign in to Backoffice.
- lume is a processor for the data a restaurant holds about its guests and staff; the restaurant is the
  controller. This needs a data processing agreement with every customer.

## Personal data lume holds

| Data | Whose | Why | Product | lume is |
|---|---|---|---|---|
| Name, email, Google account | Customers | Signing in, invitations | Backoffice | Controller |
| Business details: name, logo, address, WhatsApp contact | Customers | Shown to buyers and guests; personal data when the customer is a sole trader | Backoffice, Cellar | Controller |
| Name, email, role, PIN, shifts, clock-in times | Staff | Accounts, schedules, working-time records | Team | Processor |
| Name, phone, party size | Guests on the waiting list | The text message when a table frees up | Floor | Processor |
| Name, phone, party size, date and time, allergies, notes | Guests who book | Bookings, confirmations, reminders, cancellations | Reservations | Processor |
| Phone, visits, average spend, allergies, consent to marketing | Guests | Guest history, campaigns, review requests | CRM | Processor |
| Name, phone | Guests ordering takeaway | The message when the order is ready | Orders | Processor |
| Email or phone | Gift card recipients | Sending the gift card | Payments | Processor |
| NIF, email | Guests who ask for an invoice with their NIF | The invoice | Invoicing | Processor |

## Services that receive personal data

| Service | Receives | Where |
|---|---|---|
| DigitalOcean | Everything lume stores | Frankfurt |
| Cloudflare | Traffic to the back office, DNS | Global |
| Resend | Email addresses, email content | To check |
| Twilio | Phone numbers, message content | To check |
| Stripe | Payers' details; MB WAY phone numbers | To check |
| The invoicing provider | Invoices, with guests' NIFs | Not chosen yet |
| TheFork | Bookings made there, which it sends to lume | To check |
| Google | Bookings made there, which it sends to lume; the restaurant's reviews, which lume reads | To check |
| The AI model behind import and translation | Uploaded menus and catalogues; translated text | Not chosen yet |

## Before the first customer

- Terms of service.
- A privacy policy.
- A data processing agreement for every customer.
- A published list of the services above.

## Before the POS

- Invoices issued through a provider certified by the tax authority (AT).

## After the POS

- lume's own invoicing certified by the AT, replacing the provider.

## Open

- **The company:** the legal entity that sells lume.
- **Where Resend and Twilio keep data,** and whether that needs extra safeguards for transfers outside
  the EU.
- **How long each kind of data is kept.** Portuguese labour law requires employers to keep working-time
  records for a set period, so clock-in times cannot simply be deleted; the period needs checking.
- **Allergies are health data,** a special category under GDPR. Bookings keep them in a field of their
  own and do not delete them for now; whether to delete them after the visit is open.
