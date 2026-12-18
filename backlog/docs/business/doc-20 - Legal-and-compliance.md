---
id: doc-20
title: Legal and compliance
type: other
created_date: '2026-11-20T20:40:00Z'
updated_date: '2026-12-18T21:54:48Z'
---
What lume must have and do to sell legally, starting with Portugal. This doc organises the work; the
terms and policies themselves get a legal review before launch.

## Who is responsible for which data

- lume is the controller for its customers' data: the people who sign up and sign in to Console.
- lume is a processor for the data a restaurant holds about its guests and staff; the restaurant is the
  controller. This needs a data processing agreement with every customer.
- What a customer's own agent reads through Agents goes to the AI provider the customer chose. lume
  sends it only when the agent asks, as the person who connected it; the customer is responsible for
  where it goes, and the terms of service say so.

## Personal data lume holds

| Data | Whose | Why | Product | lume is |
|---|---|---|---|---|
| Name, email | Customers | Signing in, invitations | Console | Controller |
| Email and message | Whoever writes to `privacidade@lumeserve.com` | Answering them | All | Controller |
| Business details: name, logo, address, WhatsApp contact | Customers | Shown to buyers and guests; personal data when the customer is a sole trader | Console, Cellar | Controller |
| IP address, browser | Buyers on a seller's shared link | Serving the pages; kept only in Cloudflare's own retention, never in lume's logs or error reports. `lume-cellar` sends Sentry no IP | Cellar | Controller |
| Connected agents: which agent each person connected and when, where its sign-ins return, when its tokens were last used; the tokens only as hashes | Customers | Letting an agent act as the person who connected it, and listing it in Console's Settings so they can disconnect it | Agents | Controller |
| IP address | Whoever calls lume's API without signing in, agents connecting included | Limiting how many calls one address makes; counted in lume-api's memory, never stored or logged | All | Controller |
| Name, email, role, PIN, shifts, clock-in times | Staff | Accounts, schedules, working-time records | Team | Processor |
| Name, phone, party size | Guests on the waiting list | The text message when a table frees up | Floor | Processor |
| Name, phone, party size, date and time, allergies, notes | Guests who book | Bookings, confirmations, reminders, cancellations | Reservations | Processor |
| Phone, visits, average spend, allergies, consent to marketing | Guests | Guest history, campaigns, review requests | CRM | Processor |
| Name, phone | Guests ordering takeaway | The message when the order is ready | Orders | Processor |
| Email or phone | Gift card recipients | Sending the gift card | Payments | Processor |
| Name, phone, address | Guests ordering delivery | Delivering the order, the message when it is on its way | Delivery | Processor |
| Name, email, phone | Suppliers' contacts | Sending orders to suppliers | Stock | Processor |
| Phone, email, Apple or Google account | Guests with an account | Signing in, loyalty, notifications | Restaurant apps | Processor |
| NIF, email | Guests who ask for an invoice with their NIF | The invoice | Invoicing | Processor |

## Services that receive personal data

| Service | Receives | Where |
|---|---|---|
| Hetzner | Everything lume stores, on its server | Germany (Nuremberg) |
| Cloudflare | Traffic to Console, the API and `lume-cellar`, DNS; in R2, public files (logos, photos, technical sheets), sellers' imported files in a private bucket, and the database's backups; the mail sent to `privacidade@lumeserve.com` (Email Routing, which forwards it) | Global; R2 in its EU jurisdiction |
| Resend | Email addresses, email content | United States, under the EU Standard Contractual Clauses and the EU-US Data Privacy Framework |
| Twilio | Phone numbers, message content | SMS: Ireland (Twilio's IE1 region). WhatsApp: United States. Transfers under Twilio's Binding Corporate Rules, with the Standard Contractual Clauses as fallback |
| Grafana Cloud | Logs, metrics and alert history, with whatever personal data reaches a log line | EU |
| Sentry | Error reports, with whatever personal data reaches an error | EU |
| SAFE (AMA) | Invoice hashes, and the owner's identity when they create a signing account | Portugal |
| Stripe | Payers' details; MB WAY phone numbers | To check |
| Uber Eats, Glovo, Bolt Food | Orders placed there, with the guest's details, which they send to lume | To check |
| Apple, Google | Guests' sign-in; notifications sent to their phones | Global |
| TheFork | Bookings made there, which it sends to lume | To check |
| Google | Bookings made there, which it sends to lume; the restaurant's reviews, which lume reads | To check |
| Google (Gmail) | The mailbox `privacidade@lumeserve.com` is forwarded to: the mail's sender and content | Global |
| OpenRouter, and the provider of the model it routes to | The files a seller imports: price lists, PDFs, photos of labels | United States (OpenRouter, Inc.); the model provider's own. Import uses a free model while Cellar is tested: free providers may keep and train on what's sent, and OpenRouter signs a data processing agreement only with enterprise customers |
| The AI model behind translation | Translated text | Not chosen yet |

## How long data is kept

Where lume is a processor, the restaurant decides; these are lume's defaults and the legal minimums.

| Data | Kept | Because |
|---|---|---|
| Customer accounts and business details | While the account is open; deleted 30 days after it closes | lume's choice |
| Sign-in sessions, with the browser each was started from | 30 days after the session ends | lume's choice |
| Mail to `privacidade@lumeserve.com` | As long as it's needed to answer | lume's choice |
| Sign-in links | A day after being used, cancelled or expired | lume's choice |
| Agents' connections | 30 days after the person disconnects the agent, or after it goes 30 days unused, with their tokens | lume's choice |
| Agents' tokens | A day after expiring | lume's choice |
| Agents' requests to connect | A day after being allowed, denied or expiring | lume's choice |
| IP addresses counted for rate limits | Only in memory: two minutes after the address's last call, two hours after its last client registration | lume's choice |
| Cellar's imports | 30 days after they finish; the uploaded files until the first daily sweep after the import finishes, once they're a day old. In every account, with Cellar on or off | lume's choice |
| lume's invoices to its customers | 10 years | IRC Code, article 123(4) |
| Staff accounts, roles, shifts | Until the person leaves the team | lume's choice |
| PINs | Deleted when the person leaves the team | lume's choice |
| Clock-in times | 5 years | Labour Code, article 202(4) |
| Waiting list | Deleted when the restaurant's opening hours for that day end, unless it became a guest record (CRM 5) | lume's choice |
| Bookings and guest records, allergies included | While the restaurant's account is open | lume's choice |
| Invoices, with the guest's NIF, and the SAF-T | 10 years | IRC Code, article 123(4) |
| A restaurant that leaves lume | Offered as an export, then deleted after 30 days; invoices and clock-in times are handed over, since keeping them is the restaurant's legal duty | The data processing agreement |
| Backups | 7 days | Deletions take effect within a week |

Allergies are health data, a special category under GDPR; bookings keep them in a field of their own.
The VAT Code's article 52, rewritten by Decree-Law 49/2025, is checked with the accountant at the legal
review.

## Cookies

No page asks for consent: every cookie lume sets is needed for what the person asked, which Lei
41/2004, article 5, exempts. None tracks or measures.

| Cookie | App | Kept | Why it needs no consent |
|---|---|---|---|
| `lume_session` | Console, set for every `lumeserve.com` address | Until the session ends, or 30 days unused | Signing in, which the person asked for |
| `sidebar_state` | Console | 7 days | Remembers a choice the person made |
| `lume_cart` | `lume-cellar` | 30 days from the last change, for one seller's address | The cart the buyer is filling in |
| `lume_lang` | `lume-cellar` | 6 months | Set only when the buyer picks a language, remembering that choice |

The browser's storage also keeps Console's `lume.lastAccount` (until sign-out) and `lume.language`, and
a catalogue's place in the tab's storage.

## Alcohol

- **No age gate.** No Portuguese law requires one on a site that shows a catalogue and sells nothing;
  the sale is the seller's, agreed with the buyer on WhatsApp.
- **Selling to minors:** `lume-cellar`'s footer says "Não é permitida a venda de bebidas alcoólicas a
  menores de 18 anos.", and the terms of service make the ban (Decree-Law 50/2013) the seller's to
  uphold.
- **Advertising:** what a seller writes about a wine is theirs; the terms of service make them
  responsible for the Advertising Code's rules on alcohol (Codigo da Publicidade, article 17).

## Before the first customer

Before the Cellar release's Shared catalogue deliverable, when the first seller's catalogue goes
public:

- Terms of service: done, at `/pt/terms` and `/en/terms`.
- A privacy policy, linked from `lume-cellar`'s footer: done, at `/pt/privacy` and `/en/privacy`.
- A data processing agreement for every customer: done, at `/pt/data-processing-agreement` and `/en/data-processing-agreement`.
- A published list of the services above: done, at `/pt/services` and `/en/services`.
- The texts linked from lumeserve.com: done, on its home (`/pt/` and `/en/`) and in the footer of every
  page.

## Before Agents

Before the Cellar release's Agents deliverable lands:

- The terms of service say that a customer who connects an agent is responsible for what it reads and
  does, and for the AI provider it sends that to.
- The privacy policy lists the agents a customer connects and the IP addresses counted against the
  rate limits, with how long each is kept.

## Before the POS

- lume's invoicing software certified by the tax authority (AT): the Modelo 24 declaration, then the
  AT's review, at least 30 days, longer if it runs conformity tests.
- lume's SAFE integration approved: an email to eid@ama.pt, a protocol with the state agency (free of
  charge, renewed yearly), a signed report showing lume follows the integration guidelines, then a demo
  video, five signed sample invoices and lume's source code for review (or an eIDAS-accredited
  auditor's certification instead). Credentials follow.
- Each restaurant keeps a book of pre-printed invoices from an authorised printer, for outages: the AT
  requires invoices to be issued on them when the software cannot be reached, and recovered into it
  afterwards (DL 28/2019, article 4(4), and the AT's FAQ on it). A restaurant that skips the paper
  invoice and lets lume issue it once the connection returns goes against that guidance; the restaurant
  carries that choice.
- A qualified signature on PDF invoices sent electronically. It must be the restaurant's, not lume's
  (GNS, Comunicacao 01/2021), so lume signs through SAFE, the state's free invoice-signing service, with
  the owner's signing account; SAFE receives only each invoice's hash. SAFE covers companies and
  cooperatives, not sole traders, so a sole trader's invoices are printed by default. The requirement
  starts on 1 January 2027; the 2027 State Budget proposal may extend PDF acceptance to the end of 2027.

## Open

- **The import model once Cellar is paid for:** keep a free model, or move to a paid one whose terms
  rule out keeping and training on what's sent?
- **The company:** the legal entity that sells lume, set up after the first demo. Until it exists, the
  legal texts name the provider and the contact, without a NIF or postal address.
- **Tracking what guests do in `lume-guest`** (dishes opened, filters used) for Analytics needs their
  consent; whether anonymous, aggregated measures need it too is open.
